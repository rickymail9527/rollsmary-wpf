using AcsFabric.Data.Helper;
using GalaSoft.MvvmLight.Command;
using Newtonsoft.Json;
using RollsMary.IISMonitor.BaseService;
using RollsMary.IISMonitor.CoreService;
using RollsMary.IISMonitor.Helper;
using RollsMary.IISMonitor.Infos;
using RollsMary.IISMonitor.PlaceService;
using RollsMary.IISMonitor.RequestModels;
using RollsMary.IISMonitor.RollingService;
using RollsMary.IISMonitor.Service;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using RollsMary.SMS.ViewModel;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Linq;
using System.Net.NetworkInformation;
using System.Threading;
using System.Threading.Tasks;
using System.Windows.Input;

namespace RollsMary.IISMonitor.DataContext {

    public partial class GetIISLstResult : INotifyPropertyChanged {
        private const string CLEARROLLSMARY_OFFLINEREQUEST = "http://" + DEFAULTENDPOINT + "/RollsMary.WebAPI.OfflineTran/ApiOfflineTran/V1/ClearRollsMary_Offline";
        private const string DBNAME = "RollsMary";
        private const string DEFAULTENDPOINT = "localhost";
        private const string GETOFFLINEOALSTREQUEST = "http://" + DEFAULTENDPOINT + "/RollsMary.WebAPI.OfflineTran/ApiOfflineTran/V1/GetOfflineOALst";
        private const string GETOFFLINETRANBATCHLSTREQUEST = "http://" + DEFAULTENDPOINT + "/RollsMary.WebAPI.OfflineTran/ApiOfflineTran/V1/GetOfflineTranBatchLst";
        private const string GETOFFLINETRANDTLMAPPINGLSTREQUEST = "http://" + DEFAULTENDPOINT + "/RollsMary.WebAPI.OfflineTran/ApiOfflineTran/V1/GetOfflineTranDtlMappingLst";
        private const string GETOFFLINETRANLSTREQUEST = "http://" + DEFAULTENDPOINT + "/RollsMary.WebAPI.OfflineTran/ApiOfflineTran/V1/GetOfflineTranLst";
        private const int INTERVALSECOND = 60000;
        private const string SETFAILEDOAREQUEST = "http://" + DEFAULTENDPOINT + "/RollsMary.WebAPI.OfflineTran/ApiOfflineTran/V1/SetFailedOA";
        private const string SETONLINEREQUEST = "http://" + DEFAULTENDPOINT + "/RollsMary.WebAPI.OfflineTran/ApiOfflineTran/V1/SetOnline";
        private static Object _lockObj = new Object();
        private bool __isFailedExecution = false; //Once failed, never sync.
        private bool __isFirstTimeFailed = true;        //Once any slave machine is offline, it should not be first time //To avoid batch record will not be duplicated.
        private bool __isHQ = false;
        private bool __isOARecordStillExisted = false;
        private bool __isRunning = false;
        private bool __isTranStillExisted = false;
        private List<GetOfflineOALstResult> __lstOfflineOALstResult;
        private List<GetOfflineTranDtlMappingLstResult> __lstOfflineTranDtlMappingLstResult;
        private List<GetOfflineTranLstResult> __lstOfflineTranLstResult;
        private int __masterCompNo = 0;
        private GetOfflineTranBatchLstResult __offlineTranBatchData;
        private string __output;
        private RollsMaryInfo __repository = new RollsMaryInfo();
        private RelayCommand<object> __retryCommand;
        private Dictionary<string, string> __retryParamsDict = new Dictionary<string, string>();
        private RetryUtil __retryUtil;
        private char __wOnlineCopy;
        private Timer __timer;

        public bool IsFailedExecution {
            get { return __isFailedExecution; }
            set {
                __isFailedExecution = value;
                NotifyPropertyChanged("IsFailedExecution");
            }
        }

        public bool IsHQ {
            get { return __isHQ; }
            set { __isHQ = value; }
        }

        public bool IsOARecordStillExisted {
            get { return __isOARecordStillExisted; }
            set { __isOARecordStillExisted = value; }
        }

        public bool IsTranStillExisted {
            get { return __isTranStillExisted; }
            set { __isTranStillExisted = value; }
        }

        public List<GetOfflineOALstResult> LstOfflineOALstResult {
            get { return __lstOfflineOALstResult; }
            set { __lstOfflineOALstResult = value; }
        }

        public List<GetOfflineTranDtlMappingLstResult> LstOfflineTranDtlMappingResult {
            get { return __lstOfflineTranDtlMappingLstResult; }
            set { __lstOfflineTranDtlMappingLstResult = value; }
        }

        public List<GetOfflineTranLstResult> LstOfflineTranLstResult {
            get { return __lstOfflineTranLstResult; }
            set { __lstOfflineTranLstResult = value; }
        }

        public int MasterCompNo {
            get { return __masterCompNo; }
            set { __masterCompNo = value; }
        }

        public GetOfflineTranBatchLstResult OfflineTranBatchData {
            get { return __offlineTranBatchData; }
            set { __offlineTranBatchData = value; }
        }

        public string Output {
            get { return __output; }
            set {
                __output = string.IsNullOrEmpty(__output) ? ">" + value : __output + "\n>" + value;
                NotifyPropertyChanged("Output");
            }
        }

        public ICommand RetryCommand {
            get {
                return __retryCommand ?? (__retryCommand = new RelayCommand<object>(DoRetry));
            }
            set { }
        }

        public int? wOfflineTranCnt {
            get {
                return LstOfflineTranLstResult?.Count();
            }
            set { }
        }

        public Timer wTimer {
            get { return __timer; }
            set { __timer = value; }
        }

        public event PropertyChangedEventHandler PropertyChanged;

        private void ChangeToOnline(List<GetOfflineTranBatchLstResult> pBatchLst, DateTime pStartSyncDateTime, DateTime pEndSyncDateTime, long? pMaxRowIDForTran) {
            Dictionary<string, string> _dict = new Dictionary<string, string>();
            List<long> _stepIncluded = new List<long>();
            long? _batchRID = 0;

            // Step 16, Update batch complete
            _stepIncluded.Clear();
            _stepIncluded.AddRange(new List<long> { 16 });

            // Recover parameter before exception occurred.
            if (_stepIncluded.Contains(__retryUtil.CurrentStep.wOfflineStepRID)) {
                DateTime _tmpValue;
                if (DateTime.TryParse(__retryUtil.ParamDict["pStartSyncDateTime"], out _tmpValue)) {
                    pStartSyncDateTime = _tmpValue;
                }
                if (DateTime.TryParse(__retryUtil.ParamDict["pEndSyncDateTime"], out _tmpValue)) {
                    pEndSyncDateTime = _tmpValue;
                }
            }

            // Update Company offline batch online in HQ first
            pBatchLst.ForEach(q => {
                q.wStatus = 'C';
                q.wStartSyncDateTime = pStartSyncDateTime;
                q.wLastSyncDateTime = pEndSyncDateTime;
            });

            // Set retry parameter
            __retryParamsDict.Clear();
            __retryParamsDict.Add("batch_id", OfflineTranBatchData.RowID.ToString());
            __retryParamsDict.Add("maxRowIDForTran", pMaxRowIDForTran.ToString());
            __retryParamsDict.Add("pStartSyncDateTime", pStartSyncDateTime.ToString(ConstantString.STR_DATETIME_LONG));
            __retryParamsDict.Add("pEndSyncDateTime", pEndSyncDateTime.ToString(ConstantString.STR_DATETIME_LONG));

            __retryUtil.Run(16, _stepIncluded, () => {
                SetOfflineTranBatch(pBatchLst, "U", ref _batchRID);
            });

            // Step 17, Update Company Online
            _stepIncluded.Clear();
            _stepIncluded.AddRange(new List<long> { 17 });

            _dict.Add("comp_no", wCompNo.ToString());
            _dict.Add("start_sync_datetime", pStartSyncDateTime.ToString(ConstantString.STR_DATETIME_LONG));
            _dict.Add("last_sync_datetime", pEndSyncDateTime.ToString(ConstantString.STR_DATETIME_LONG));

            // Set retry parameters
            __retryParamsDict.Clear();
            __retryParamsDict = _dict;
            __retryParamsDict.Add("batch_id", OfflineTranBatchData.RowID.ToString());
            __retryParamsDict.Add("maxRowIDForTran", pMaxRowIDForTran.ToString());

            // Recover parameter before exception occurred.
            if (_stepIncluded.Contains(__retryUtil.CurrentStep.wOfflineStepRID)) {
                _dict.Clear();
                _dict = __retryUtil.ParamDict.Where(q => q.Key != "batch_id").ToDictionary(q => q.Key, q => q.Value);
            }

            __retryUtil.Run(17, _stepIncluded, () => {
                PostOfflineDataFromComp<string>(SETONLINEREQUEST, _dict);
            });

            //Update Interface
            //OfflineTranBatchData.wLastSyncDateTime = pEndSyncDateTime;
            OfflineTranBatchData = null;
            LstOfflineOALstResult = null;
            LstOfflineTranLstResult = null;
            LstOfflineTranDtlMappingResult = null;

            NotifyPropertyChanged("wOfflineTranCnt");
            NotifyPropertyChanged("LstOfflineTranLstResult");
            NotifyPropertyChanged("OfflineTranBatchData");
        }

        private void DoCleanUp(long? pMaxRowIDForTran) {
            Dictionary<string, string> _dict = new Dictionary<string, string>();

            List<long> _stepIncluded = new List<long>();

            _dict.Add("comp_no", wCompNo.ToString());

            // Set retry parameters
            __retryParamsDict.Clear();
            __retryParamsDict = _dict;
            __retryParamsDict.Add("maxRowIDForTran", pMaxRowIDForTran.ToString());
            __retryParamsDict.Add("batch_id", OfflineTranBatchData.RowID.ToString());

            // Step 15, Post a request CLEARROLLSMARY_OFFLINEREQUEST
            _stepIncluded.Clear();
            _stepIncluded.AddRange(new List<long> { 15 });
            __retryUtil.Run(15, _stepIncluded, () => {
                PostOfflineDataFromComp<string>(CLEARROLLSMARY_OFFLINEREQUEST, _dict);
            });
        }

        /// <summary>
        /// The main logic of local company
        /// </summary>
        private void DoCompany() {
            List<GetOfflineTranBatchLstResult> _lstOfflineTranBatchLstResult = new List<GetOfflineTranBatchLstResult>();
            long? _batchRID = 0;

            SetIIS();

            //Batch record is already existed, step does not be performed.
            if (wIsOnline == 'N' && __isFirstTimeFailed) {
                //Batch record is genereated.
                __isFirstTimeFailed = false;
                _lstOfflineTranBatchLstResult.Add(new GetOfflineTranBatchLstResult() { RowID = 0, wStatus = 'O', wOfflineDateTime = (DateTime)wLastOfflineDateTime, wStartSyncDateTime = null, wLastSyncDateTime = null });
                SetOfflineTranBatch(_lstOfflineTranBatchLstResult, "I", ref _batchRID);
                OfflineTranBatchData = GetOfflineTranBatch(_batchRID);
                //Update Interface
                NotifyPropertyChanged("OfflineTranBatchData");
            }
        }

        /// <summary>
        /// The main logic of HQ
        /// </summary>
        private void DoHQ() {
            long? _maxRowIDForTran = 0;
            long? _batchRID = 0;
            long? _maxRowIDForOA = 0;
            int? _syncCnt = 0; // Just for debug
            List<GetOfflineTranBatchLstResult> _lstOfflineTranBatchLstResult = new List<GetOfflineTranBatchLstResult>();
            List<long> _stepIncluded = new List<long>();
            Dictionary<string, string> _dict = new Dictionary<string, string>();
            DateTime _startSyncDateTime;
            DateTime _endSyncDateTime;

            wIsOnline = wIsOnline == '-' ? 'Y' : wIsOnline; // Only in synchronization mode, status will be changed to '-', revert the status to the beginning of synchronization

            //Status is changed from offline to online
            if (wIsOnline == 'Y' && __wOnlineCopy != wIsOnline) {
                wIsOnline = '-'; // Status is online but synchronizing...
                NotifyPropertyChanged("wIsOnline");

                // Get the stored batch back
                if (__retryUtil.CurrentStep.wOfflineStepRID > 2) {
                    long _tmpBatchRID = 0;
                    GetOfflineTranBatchLstResult _tmpBatchItem;
                    if (long.TryParse(__retryUtil.ParamDict["batch_id"], out _tmpBatchRID)) {
                        if (_tmpBatchRID > 0) {
                            _tmpBatchItem = GetOfflineTranBatch(_tmpBatchRID);
                            _lstOfflineTranBatchLstResult = new List<GetOfflineTranBatchLstResult>() { _tmpBatchItem };
                        }
                    }
                } else {
                    // Step 1, Post a request GETOFFLINETRANBATCHLSTREQUEST
                    _stepIncluded.Clear();
                    _stepIncluded.AddRange(new List<long> { 1, 2 });

                    // Set retry parameters
                    _dict.Add("row_id", "0");
                    __retryParamsDict = _dict;

                    // Recover parameter before exception occurred.
                    if (_stepIncluded.Contains(__retryUtil.CurrentStep.wOfflineStepRID)) {
                        _dict.Clear();
                        _dict = __retryUtil.ParamDict;
                    }

                    __retryUtil.Run(1, _stepIncluded, () => {
                        //GetOfflineTranBatchLst from company
                        _lstOfflineTranBatchLstResult = PostOfflineDataFromComp<GetOfflineTranBatchLstResult>(GETOFFLINETRANBATCHLSTREQUEST, _dict);
                    });
                }

                if (_lstOfflineTranBatchLstResult != null && _lstOfflineTranBatchLstResult.Count() > 0) {
                    _startSyncDateTime = DateTime.UtcNow.AddHours(8);

                    // Step 2, Save batch
                    _stepIncluded.Clear();
                    _stepIncluded.AddRange(new List<long> { 2 });
                    __retryUtil.Run(2, _stepIncluded, () => {
                        SetOfflineTranBatch(_lstOfflineTranBatchLstResult, "I", ref _batchRID);
                    });

                    OfflineTranBatchData = _lstOfflineTranBatchLstResult.FirstOrDefault();
                    OfflineTranBatchData.wStartSyncDateTime = _startSyncDateTime;

                    // Update Interface
                    NotifyPropertyChanged("OfflineTranBatchData");

                    IsTranStillExisted = true;
                    // Repeat calling API, synchronizing until no offline records found
                    // Start Transaction....
                    do {
                        // Step 3, 4, 5, Repeat calling OA record first
                        RunOAProc(ref _maxRowIDForOA);

                        // GetOfflineTranLst from company
                        if (!IsFailedExecution) {
                            _dict.Clear();
                            _dict.Add("row_id", _maxRowIDForTran.ToString());
                            _dict.Add("comp_no", wCompNo.ToString());

                            // Set retry parameters
                            __retryParamsDict.Clear();
                            __retryParamsDict = _dict;
                            __retryParamsDict.Add("batch_id", OfflineTranBatchData.RowID.ToString());

                            // Recover parameter before exception occurred in step 6 - 10.
                            if (__retryUtil.CurrentStep.wOfflineStepRID > 5 && __retryUtil.CurrentStep.wOfflineStepRID < 11) {
                                _dict["row_id"] = __retryUtil.ParamDict["row_id"];
                                _dict["comp_no"] = __retryUtil.ParamDict["comp_no"];
                            }

                            // Step 6, Get Offline Tran & Dtl
                            _stepIncluded.Clear();
                            _stepIncluded.AddRange(new List<long> { 6, 8, 9 });
                            __retryUtil.Run(6, _stepIncluded, () => {
                                LstOfflineTranLstResult = PostOfflineDataFromComp<GetOfflineTranLstResult>(GETOFFLINETRANLSTREQUEST, _dict);
                            });

                            // Step 7, Get Mapping
                            _stepIncluded.Clear();
                            _stepIncluded.AddRange(new List<long> { 7, 10 });
                            __retryUtil.Run(7, _stepIncluded, () => {
                                LstOfflineTranDtlMappingResult = PostOfflineDataFromComp<GetOfflineTranDtlMappingLstResult>(GETOFFLINETRANDTLMAPPINGLSTREQUEST, _dict);
                            });

                            //Find the number of records 
                            // Or failed step beyond here.
                            IsTranStillExisted = (LstOfflineTranLstResult != null && LstOfflineTranLstResult.Count() > 0) || (__retryUtil.CurrentStep.wOfflineStepRID >= 8 && __retryUtil.CurrentStep.wOfflineStepRID <= 14);
                            //Exit and finish syncing if no records
                            if (!IsTranStillExisted) {
                                // Step 3, 4, 5 Check OA record again before leave.
                                RunOAProc(ref _maxRowIDForOA);

                                // IsTranStillExisted will be true if OA records have found again
                                continue;
                            }

                            // For Step 8 - 9
                            if (__retryUtil.CurrentStep.wOfflineStepRID > 9) {
                                long _tmpMaxRowIDForTran = 0;

                                if (long.TryParse(__retryUtil.ParamDict["maxRowIDForTran"], out _tmpMaxRowIDForTran)) {
                                    _maxRowIDForTran = _tmpMaxRowIDForTran;
                                }
                            } else {
                                // Step 8, Save Offline Tran records in HQ first
                                _stepIncluded.Clear();
                                _stepIncluded.AddRange(new List<long> { 8 });
                                __retryUtil.Run(8, _stepIncluded, () => {
                                    SetOfflineTran(LstOfflineTranLstResult, "I");
                                });

                                // Step 9, Save Offline Tran Dtl records in HQ first
                                _stepIncluded.Clear();
                                _stepIncluded.AddRange(new List<long> { 9 });
                                __retryUtil.Run(9, _stepIncluded, () => {
                                    SetOfflineTranDtl(LstOfflineTranLstResult, "I");
                                });
                            }

                            // Set retry parameters
                            __retryParamsDict["maxRowIDForTran"] = _maxRowIDForTran.ToString();

                            // Step 10, Save mapping in HQ first
                            _stepIncluded.Clear();
                            _stepIncluded.AddRange(new List<long> { 10 });
                            __retryUtil.Run(10, _stepIncluded, () => {
                                SetOfflineTranDtlMapping(LstOfflineTranDtlMappingResult, "I");
                            });

                            //Refresh the line
                            LstOfflineTranLstResult = GetOfflineTranLst(_maxRowIDForTran);

                            //Update Interface
                            NotifyPropertyChanged("wOfflineTranCnt");
                            NotifyPropertyChanged("LstOfflineTranLstResult");

                            // Step 11, 12, 13, 14, Sync into HQ
                            SyncOfflineTran();

                            _maxRowIDForTran = LstOfflineTranLstResult.Select(q => q.RowID).DefaultIfEmpty().Max(); // Look for latest data by new row id
                        }

                        _syncCnt++;
                    } while (IsTranStillExisted && !IsFailedExecution);
                    //End Transaction....

                    if (!IsFailedExecution) {
                        //Set up online
                        _endSyncDateTime = DateTime.UtcNow.AddHours(8);

                        // Step 15, Clean up RollsMary_Offline
                        DoCleanUp(_maxRowIDForTran);

                        // Step 16, 17, Change To Online
                        if (!IsFailedExecution) {
                            ChangeToOnline(_lstOfflineTranBatchLstResult, _startSyncDateTime, _endSyncDateTime, _maxRowIDForTran);
                        }
                    }
                }

                if (!IsFailedExecution)
                    wIsOnline = 'Y'; //Finished synchronzing...
            }

            if (__wOnlineCopy != wIsOnline)
                __wOnlineCopy = wIsOnline;

            SetIIS();
        }

        /// <summary>
        /// Both HQ and Companies will ping each others
        /// </summary>
        private void DoPing() {
            try {
                Ping _sender = new Ping();
                PingReply _reply;
                DateTime _dt = DateTime.UtcNow.AddHours(8);

                // send ping message
                _reply = _sender.Send(wAddress);
                wLastCheckDateTime = _dt;
                //s.wIsOnline = 'Y';

                if (wIsOnline == 'N' && _reply.Status == IPStatus.Success && IsHQ) {
                    wIsOnline = 'Y';
                } else if (_reply.Status != IPStatus.Success) {
                    wLastOfflineDateTime = _dt;
                    wIsOnline = 'N';

                    NotifyPropertyChanged("wLastOfflineDateTime");
                    LogUtil.Log(LogType.Trace, wAddress + " Failed to Connect.");
                }

                NotifyPropertyChanged("wLastCheckDateTime");
            } catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
            }
        }

        /// <summary>
        /// Retry an offline transaction
        /// </summary>
        /// <param name="obj"></param>
        private void DoRetry(object obj) {
            if (!IsHQ)
                return;

            __isFailedExecution = false;

            DoHQ();

            if (!__isFailedExecution)
                __isRunning = false;
        }

        private void ExecuteChipTran(GetOfflineTranLstResult pOfflineTranData, ref long? pRIDInHQForLaterUse) {
            BaseRepository _baseRepository = new BaseRepository();
            List<long> _stepIncluded = new List<long>();
            long _tmpRIDInHQForLaterUse = pRIDInHQForLaterUse ?? 0;
            Dictionary<string, string> _tmpRetryParamsDict = new Dictionary<string, string>(__retryParamsDict);
            SetTransferCentreRp _u = new SetTransferCentreRp();
            bool _isContained = false;

            if (pOfflineTranData.wDtlType.EndsWith(OFFLINE_TRAN_METHOD.SETTRANSFERCENTRE)) {
                #region SETTRANSFERCENTRE
                // Step 11, SetTransferCentre
                _stepIncluded.Clear();
                _stepIncluded.AddRange(new List<long> { 11 });

                __retryUtil.Run(11, _stepIncluded, () => {
                    try {
                        SetTransferCentreRt _rt = JsonConvert.DeserializeObject<SetTransferCentreRt>(pOfflineTranData.wParams);
                        _rt.bIsOffline = false; // Running in online status

                        _u = _baseRepository.SetTransferCentre(_rt);

                        if (_u.ErrCode > 0) {
                            throw new Exception(_u.msg);
                        }
                    } catch (Exception _ex) {
                        LogUtil.Log(LogType.Error, _ex);
                        IsFailedExecution = true;
                        Output = _ex.ToString();
                        __retryUtil.SetCurrentStepFailed(_ex.ToString(), _tmpRetryParamsDict); // Change status to failed
                    }
                }, pOfflineTranData.wDtlRowID);

                if (!IsFailedExecution) {
                    long _tmpChipTranRID = 0;

                    // Step 12, SetTransferCentre_Offline_Sync
                    _stepIncluded.Clear();
                    _stepIncluded.AddRange(new List<long> { 12 });

                    // Recover parameter before exception occurred.
                    if (_stepIncluded.Contains(__retryUtil.CurrentStep.wOfflineStepRID) &&
                        long.TryParse(__retryUtil.ParamDict["pChipTranRID"], out _tmpChipTranRID) &&
                        long.TryParse(__retryUtil.ParamDict["pRIDInHQForLaterUse"], out _tmpRIDInHQForLaterUse)) {
                        _isContained = true;
                    }

                    __retryUtil.Run(12, _stepIncluded, () => {
                        try {
                            SetTransferCentre_Offline_SyncRt _offlineRt = new SetTransferCentre_Offline_SyncRt() {
                                pCompNo = MasterCompNo,
                                pOfflineDtlRID = pOfflineTranData.wDtlRowID
                            };
                            int? _errCode = 0;
                            string _errMsg = string.Empty;

                            if (_isContained) {
                                _offlineRt.pChipTranRID = _tmpChipTranRID;
                            } else {
                                List<Share.Models.SetTransferCentreSMSModel> _lst = _u.wLst.Select(q => q.CastWithPropertyNames<Share.Models.SetTransferCentreSMSModel>()).ToList();

                                _tmpRIDInHQForLaterUse = _lst.Select(q => q.RowID).FirstOrDefault() ?? 0;

                                _offlineRt.pChipTranRID = _lst.Select(q => q.RowID ?? 0).FirstOrDefault();
                            }

                            // Set retry parameters
                            _tmpRetryParamsDict.Add("pChipTranRID", _offlineRt.pChipTranRID.ToString());
                            _tmpRetryParamsDict.Add("pRIDInHQForLaterUse", _tmpRIDInHQForLaterUse.ToString());

                            __repository.SetTransferCentre_Offline_Sync(_offlineRt, ref _errCode, ref _errMsg);

                            if (_errCode > 0) {
                                throw new Exception(_errMsg);
                            }
                        } catch (Exception _ex) {
                            LogUtil.Log(LogType.Error, _ex);
                            IsFailedExecution = true;
                            Output = _ex.ToString();
                            __retryUtil.SetCurrentStepFailed(_ex.ToString(), _tmpRetryParamsDict); // Change status to failed
                        }
                    }, pOfflineTranData.wDtlRowID);

                    pRIDInHQForLaterUse = _tmpRIDInHQForLaterUse;
                }
                #endregion SETTRANSFERCENTRE
            } else if (pOfflineTranData.wDtlType.EndsWith(OFFLINE_TRAN_METHOD.SETTRANSFERSMS)) {
                #region SETTRANSFERSMS
                // Step 11, SetTransferSMS
                _stepIncluded.Clear();
                _stepIncluded.AddRange(new List<long> { 11 });

                //Recover parameter before exception occurred.
                if (_stepIncluded.Contains(__retryUtil.CurrentStep.wOfflineStepRID) && long.TryParse(__retryUtil.ParamDict["pRIDInHQForLaterUse"], out _tmpRIDInHQForLaterUse)) {
                    _isContained = true;
                }

                __retryUtil.Run(11, _stepIncluded, () => {
                    try {
                        // Set retry parameters
                        _tmpRetryParamsDict.Add("pRIDInHQForLaterUse", _tmpRIDInHQForLaterUse.ToString());

                        SetTransferSMS(pOfflineTranData, _tmpRIDInHQForLaterUse);
                    } catch (Exception _ex) {
                        LogUtil.Log(LogType.Error, _ex);
                        IsFailedExecution = true;
                        Output = _ex.ToString();
                        __retryUtil.SetCurrentStepFailed(_ex.ToString(), _tmpRetryParamsDict); // Change status to failed
                    }
                }, pOfflineTranData.wDtlRowID);
                #endregion SETTRANSFERSMS
            }
        }

        private void ExecuteCore(GetOfflineTranLstResult pOfflineTranData) {
            CoreRepository _coreRepository = new CoreRepository();
            List<long> _stepIncluded = new List<long>();
            Dictionary<string, string> _tmpRetryParamsDict = new Dictionary<string, string>(__retryParamsDict);
            SetSwitchCompShiftRt _rt = new SetSwitchCompShiftRt();
            SetSwitchCompShiftRp _rp = new SetSwitchCompShiftRp();

            if (pOfflineTranData.wDtlType.EndsWith(OFFLINE_TRAN_METHOD.SETSWITCHCOMPSHIFT)) {
                #region SETSWITCHCOMPSHIFT
                // Step 11, SetSwitchCompShift
                _stepIncluded.Clear();
                _stepIncluded.AddRange(new List<long> { 11 });

                __retryUtil.Run(11, _stepIncluded, () => {
                    try {
                        _rt = JsonConvert.DeserializeObject<SetSwitchCompShiftRt>(pOfflineTranData.wParams);
                        _rt.bIsOffline = false; // Running in online status

                        _rp = _coreRepository.SetSwitchCompShift(_rt);

                        if (_rp.ErrCode > 0) {
                            throw new Exception(_rp.msg);
                        }
                    } catch (Exception _ex) {
                        LogUtil.Log(LogType.Error, _ex);
                        IsFailedExecution = true;
                        Output = _ex.ToString();
                        __retryUtil.SetCurrentStepFailed(_ex.ToString(), _tmpRetryParamsDict); // Change status to failed
                    }
                }, pOfflineTranData.wDtlRowID);

                if (!IsFailedExecution) {
                    bool _isContained = false;
                    long _tmpCompShiftRID = 0;
                    // Step 12, SetSwitchCompShift_Offline_Sync
                    _stepIncluded.Clear();
                    _stepIncluded.AddRange(new List<long> { 12 });


                    // Recover parameter before exception occurred.
                    if (_stepIncluded.Contains(__retryUtil.CurrentStep.wOfflineStepRID) && long.TryParse(__retryUtil.ParamDict["pCompShiftRID"], out _tmpCompShiftRID)) {
                        _isContained = true;
                    }

                    __retryUtil.Run(12, _stepIncluded, () => {
                        try {
                            SetSwitchCompShift_Offline_SyncRt _offlineRt = new SetSwitchCompShift_Offline_SyncRt() {
                                pParamUpdateXMLStr = pOfflineTranData.wParamsUpdate,
                                pMainCompNo = MasterCompNo,
                                pCompNo = _rt.pCompNo,
                                pCageCodeIn = _rt.pCageCodeIn,
                                pCompShiftRID = _isContained ? _tmpCompShiftRID : _rp.wData.RowID ?? 0,
                                pOfflineDtlRID = pOfflineTranData.wDtlRowID
                            };
                            int? _errCode = 0;
                            string _errMsg = string.Empty;

                            // Set retry parameters
                            _tmpRetryParamsDict.Add("pCompShiftRID", _offlineRt.pCompShiftRID.ToString());

                            __repository.SetSwitchCompShift_Offline_Sync(_offlineRt, ref _errCode, ref _errMsg);

                            if (_errCode > 0) {
                                throw new Exception(_errMsg);
                            }
                        } catch (Exception _ex) {
                            LogUtil.Log(LogType.Error, _ex);
                            IsFailedExecution = true;
                            Output = _ex.ToString();
                            __retryUtil.SetCurrentStepFailed(_ex.ToString(), _tmpRetryParamsDict); // Change status to failed
                        }
                    }, pOfflineTranData.wDtlRowID);
                }
                #endregion SETSWITCHCOMPSHIFT
            }
        }

        private void ExecutePlace(GetOfflineTranLstResult pOfflineTranData, ref long? pRIDInHQForLaterUse) {
            PlaceRepository _placeRepository = new PlaceRepository();
            List<GetOfflineTranDtlMappingLstResult> _mapLst = null;
            List<long> _stepIncluded = new List<long>();
            int? _errCode = 0;
            string _errMsg = string.Empty;
            long _tmpRIDInHQForLaterUse = pRIDInHQForLaterUse ?? 0;
            Dictionary<string, string> _tmpRetryParamsDict = new Dictionary<string, string>(__retryParamsDict);
            bool _isContained = false;

            if (pOfflineTranData.wDtlType.EndsWith(OFFLINE_TRAN_METHOD.SETWINLOSS_PLACE)) {
                #region SETWINLOSS_PLACE
                SetCustWinLossRp _rp = new SetCustWinLossRp();
                long _tmpCustWinLossRID = 0;

                // Step 11, SetCustWinLoss
                _stepIncluded.Clear();
                _stepIncluded.AddRange(new List<long> { 11 });

                __retryUtil.Run(11, _stepIncluded, () => {
                    try {
                        SetCustWinLossRt _rt = JsonConvert.DeserializeObject<SetCustWinLossRt>(pOfflineTranData.wParams);
                        _rt.bIsOffline = false; // Running in online status
                        _rp = _placeRepository.SetCustWinLoss(_rt);

                        if (_rp.ErrCode > 0) {
                            throw new Exception(_rp.msg);
                        }
                    } catch (Exception _ex) {
                        LogUtil.Log(LogType.Error, _ex);
                        IsFailedExecution = true;
                        Output = _ex.ToString();
                        __retryUtil.SetCurrentStepFailed(_ex.ToString(), _tmpRetryParamsDict); // Change status to failed
                    }
                }, pOfflineTranData.wDtlRowID);

                if (!IsFailedExecution) {
                    pRIDInHQForLaterUse = _rp.wCustWinLossRowID;

                    // Step 12, SetWinLoss_PLACE_Offline_Sync
                    _stepIncluded.Clear();
                    _stepIncluded.AddRange(new List<long> { 12 });

                    // Recover parameter before exception occurred.
                    if (_stepIncluded.Contains(__retryUtil.CurrentStep.wOfflineStepRID) &&
                        long.TryParse(__retryUtil.ParamDict["pCustWinLossRID"], out _tmpCustWinLossRID)) {
                        _isContained = true;
                    }

                    __retryUtil.Run(12, _stepIncluded, () => {
                        try {
                            SetWinLoss_PLACE_Offline_SyncRt _offlineRt = new SetWinLoss_PLACE_Offline_SyncRt() {
                                pParamUpdateXMLStr = pOfflineTranData.wParamsUpdate,
                                pCompNo = MasterCompNo,
                                pOfflineDtlRID = pOfflineTranData.wDtlRowID
                            };

                            if (_isContained) {
                                _offlineRt.pCustWinLossRID = _tmpCustWinLossRID;
                            } else {
                                _offlineRt.pCustWinLossRID = _rp.wCustWinLossRowID;
                            }

                            // Set retry parameters
                            _tmpRetryParamsDict.Add("pCustWinLossRID", _offlineRt.pCustWinLossRID.ToString());

                            __repository.SetWinLoss_PLACE_Offline_Sync(_offlineRt, ref _errCode, ref _errMsg);

                            if (_errCode > 0) {
                                throw new Exception(_errMsg);
                            }
                        } catch (Exception _ex) {
                            LogUtil.Log(LogType.Error, _ex);
                            IsFailedExecution = true;
                            Output = _ex.ToString();
                            __retryUtil.SetCurrentStepFailed(_ex.ToString(), _tmpRetryParamsDict); // Change status to failed
                        }
                    }, pOfflineTranData.wDtlRowID);
                }
                #endregion SETWINLOSS_PLACE
            } else if (pOfflineTranData.wDtlType.EndsWith(OFFLINE_TRAN_METHOD.SETCUSTWINLOSSREMARK)) {
                #region SETCUSTWINLOSSREMARK
                if (pRIDInHQForLaterUse > 0) {
                    long _tmpCustWinLossRowID = 0;

                    // Step 11, SetRemark
                    _stepIncluded.Clear();
                    _stepIncluded.AddRange(new List<long> { 11 });

                    //Recover parameter before exception occurred.
                    // Cannot use out or ref parameter inside lambda expression
                    if (_stepIncluded.Contains(__retryUtil.CurrentStep.wOfflineStepRID) &&
                        long.TryParse(__retryUtil.ParamDict["pRIDInHQForLaterUse"], out _tmpCustWinLossRowID)) {
                        _isContained = true;
                    }

                    __retryUtil.Run(11, _stepIncluded, () => {
                        try {
                            SetRemarkRt _rt = JsonConvert.DeserializeObject<SetRemarkRt>(pOfflineTranData.wParams);
                            _rt.bIsOffline = false; // Running in online status
                            SetRemarkRp _rp = new SetRemarkRp();

                            // Set retry parameters
                            _tmpRetryParamsDict.Add("pRIDInHQForLaterUse", (_isContained ? _tmpCustWinLossRowID : _tmpRIDInHQForLaterUse).ToString());

                            _rt.pLst.Select(q => { q.wCustWinLossTranRID = (_isContained ? _tmpCustWinLossRowID : _tmpRIDInHQForLaterUse); return q; }).ToArray(); // Update to HQ CustWinLossRID

                            _rp = _placeRepository.SetRemark(_rt);

                            if (_rp.ErrCode > 0) {
                                throw new Exception(_errMsg);
                            }
                        } catch (Exception _ex) {
                            LogUtil.Log(LogType.Error, _ex);
                            IsFailedExecution = true;
                            Output = _ex.ToString();
                            __retryUtil.SetCurrentStepFailed(_ex.ToString(), _tmpRetryParamsDict); // Change status to failed
                        }
                    }, pOfflineTranData.wDtlRowID);

                    if (!IsFailedExecution) {
                        // Step 12, SetCustWinLossRemark_Offline_Sync
                        _stepIncluded.Clear();
                        _stepIncluded.AddRange(new List<long> { 12 });

                        //Recover parameter before exception occurred.
                        // Cannot use out or ref parameter inside lambda expression
                        if (_stepIncluded.Contains(__retryUtil.CurrentStep.wOfflineStepRID) &&
                            long.TryParse(__retryUtil.ParamDict["pRIDInHQForLaterUse"], out _tmpCustWinLossRowID)) {
                            _isContained = true;
                        }

                        __retryUtil.Run(12, _stepIncluded, () => {
                            try {
                                // Set retry parameters
                                _tmpRetryParamsDict["pRIDInHQForLaterUse"] = (_isContained ? _tmpCustWinLossRowID : _tmpRIDInHQForLaterUse).ToString();

                                SetCustWinLossRemark_Offline_SyncRt _offlineRt = new SetCustWinLossRemark_Offline_SyncRt() {
                                    pCompNo = MasterCompNo,
                                    pCustWinLossRID = (_isContained ? _tmpCustWinLossRowID : _tmpRIDInHQForLaterUse),
                                    pOfflineDtlRID = pOfflineTranData.wDtlRowID
                                };

                                __repository.SetCustWinLossRemark_Offline_Sync(_offlineRt, ref _errCode, ref _errMsg);

                                if (_errCode > 0) {
                                    throw new Exception(_errMsg);
                                }
                            } catch (Exception _ex) {
                                LogUtil.Log(LogType.Error, _ex);
                                IsFailedExecution = true;
                                Output = _ex.ToString();
                                __retryUtil.SetCurrentStepFailed(_ex.ToString(), _tmpRetryParamsDict); // Change status to failed
                            }
                        }, pOfflineTranData.wDtlRowID);
                    }
                }
                #endregion SETCUSTWINLOSSREMARK
            }
            //else if (pOfflineTranData.wDtlType.EndsWith(OFFLINE_TRAN_METHOD.SETCUSTWINLOSSSTAFF)) {
            //    SetCustWinLossStaffRt _rt = JsonConvert.DeserializeObject<SetCustWinLossStaffRt>(pOfflineTranData.wParams);
            //    _rt.bIsOffline = false; // Running in online status
            //    SetCustWinLossStaffRp _rp = _placeRepository.SetCustWinLossStaff(_rt);
            //    _errCode = _rp.ErrCode;
            //    _errMsg = _rp.msg;

            //    if (_errMsg == "OK") {
            //    }
            //}
            else if (pOfflineTranData.wDtlType.EndsWith(OFFLINE_TRAN_METHOD.SETTRANSFERSMS)) {
                #region SETTRANSFERSMS
                // Step 11, SetTransferSMS
                _stepIncluded.Clear();
                _stepIncluded.AddRange(new List<long> { 11 });

                //Recover parameter before exception occurred.
                if (_stepIncluded.Contains(__retryUtil.CurrentStep.wOfflineStepRID) && long.TryParse(__retryUtil.ParamDict["pRIDInHQForLaterUse"], out _tmpRIDInHQForLaterUse)) {
                    _isContained = true;
                }

                __retryUtil.Run(11, _stepIncluded, () => {
                    try {
                        // Set retry parameters
                        _tmpRetryParamsDict.Add("pRIDInHQForLaterUse", _tmpRIDInHQForLaterUse.ToString());

                        SetTransferSMS(pOfflineTranData, _tmpRIDInHQForLaterUse);
                    } catch (Exception _ex) {
                        LogUtil.Log(LogType.Error, _ex);
                        IsFailedExecution = true;
                        Output = _ex.ToString();
                        __retryUtil.SetCurrentStepFailed(_ex.ToString(), _tmpRetryParamsDict); // Change status to failed
                    }
                }, pOfflineTranData.wDtlRowID);
                #endregion SETTRANSFERSMS
            }
            //else if (pOfflineTranData.wDtlType.EndsWith(OFFLINE_TRAN_METHOD.UPDATEAGENTTYPERATIO)) {
            //    UpdateAgentTypeRatioRt _rt = JsonConvert.DeserializeObject<UpdateAgentTypeRatioRt>(pOfflineTranData.wParams);
            //    _rt.bIsOffline = false; // Running in online status
            //    string _rp = _placeRepository.UpdateAgentTypeRatio(_rt);
            //    _errMsg = _rp;

            //    if (_errMsg == "OK") {
            //    }
            //}
            //else if (pOfflineTranData.wDtlType.EndsWith(OFFLINE_TRAN_METHOD.SETQUICKTRANREQUEST)) {
            //    PlaceService.SetQuickTranRequestWithLoginUsrRt _rt = JsonConvert.DeserializeObject<PlaceService.SetQuickTranRequestWithLoginUsrRt>(pOfflineTranData.wParams);
            //    _rt.bIsOffline = false; // Running in online status
            //    PlaceService.SetQuickTranRequestWithLoginUsrRp _rp = _placeRepository.SetQuickTranRequestWithLoginUsr(_rt);
            //    _errCode = _rp.ErrCode;
            //    _errMsg = _rp.msg;

            //    if (_errMsg == "OK") {
            //    }
            //}
            else if (pOfflineTranData.wDtlType.EndsWith(OFFLINE_TRAN_METHOD.SETSHIFTCUT_PLACE)) {
                #region SETSHIFTCUT_PLACE
                // Step 11, SetShiftCut_PLACE_Offline_Sync, In SP SetShiftCut_PLACE_Offline_Sync, original operation and sync is performed.
                _stepIncluded.Clear();
                _stepIncluded.AddRange(new List<long> { 11 });

                __retryUtil.Run(11, _stepIncluded, () => {
                    try {
                        SetShiftCut_PLACE_Offline_SyncRt _offlineRt = JsonConvert.DeserializeObject<SetShiftCut_PLACE_Offline_SyncRt>(pOfflineTranData.wParams);
                        _offlineRt.pParamUpdateXMLStr = pOfflineTranData.wParamsUpdate;
                        _offlineRt.pOfflineDtlRID = pOfflineTranData.wDtlRowID;

                        __repository.SetShiftCut_PLACE_Offline_Sync(_offlineRt, ref _errCode, ref _errMsg);

                        if (_errCode > 0) {
                            throw new Exception(_errMsg);
                        }
                    } catch (Exception _ex) {
                        LogUtil.Log(LogType.Error, _ex);
                        IsFailedExecution = true;
                        Output = _ex.ToString();
                        __retryUtil.SetCurrentStepFailed(_ex.ToString(), _tmpRetryParamsDict); // Change status to failed
                    }
                }, pOfflineTranData.wDtlRowID);
                #endregion SETSHIFTCUT_PLACE
            } else if (pOfflineTranData.wDtlType.EndsWith(OFFLINE_TRAN_METHOD.SETPLACEQUITROLLTRAN)) {
                #region SETPLACEQUITROLLTRAN
                // Step 11, SetPlaceQuitRollTran
                _stepIncluded.Clear();
                _stepIncluded.AddRange(new List<long> { 11 });

                __retryUtil.Run(11, _stepIncluded, () => {
                    try {
                        SetPlaceQuitRollTranRt _rt = JsonConvert.DeserializeObject<SetPlaceQuitRollTranRt>(pOfflineTranData.wParams);
                        SetPlaceQuitRollTranRp _rp = new SetPlaceQuitRollTranRp();
                        long _tranNo = 0;
                        string _tranNoStr = _rt.pRollTranTranNo;
                        long _onlineTranNo = 0;

                        //Get back online tranNo first
                        if (long.TryParse(_tranNoStr, out _tranNo)) {
                            _mapLst = GetOfflineTranDtlMappingLst(pOfflineTranData.wCompNo, _tranNo);
                            _onlineTranNo = _mapLst.Select(q => q.wOnlineRID).FirstOrDefault();

                            if (_mapLst != null && _mapLst.Count() > 0) {
                                _rt.bIsOffline = false; // Running in online status

                                _rt.pRollTranTranNo = _onlineTranNo.ToString();

                                _rp = _placeRepository.SetPlaceQuitRollTran(_rt);

                                if (_rp.ErrCode > 0) {
                                    throw new Exception(_errMsg);
                                }
                            }
                        }
                    } catch (Exception _ex) {
                        LogUtil.Log(LogType.Error, _ex);
                        IsFailedExecution = true;
                        Output = _ex.ToString();
                        __retryUtil.SetCurrentStepFailed(_ex.ToString(), _tmpRetryParamsDict); // Change status to failed
                    }
                }, pOfflineTranData.wDtlRowID);
                #endregion SETPLACEQUITROLLTRAN
            }
        }

        private void ExecuteRolling(GetOfflineTranLstResult pOfflineTranData, ref long? pRIDInHQForLaterUse) {
            RollingRepository _rollingRepository = new RollingRepository();
            List<GetOfflineTranDtlMappingLstResult> _mapLst = null;
            List<long> _stepIncluded = new List<long>();
            int? _errCode = 0;
            string _errMsg = string.Empty;
            long _tmpRIDInHQForLaterUse = pRIDInHQForLaterUse ?? 0;
            Dictionary<string, string> _tmpRetryParamsDict = new Dictionary<string, string>(__retryParamsDict);
            bool _isContained = false;

            if (pOfflineTranData.wDtlType.EndsWith(OFFLINE_TRAN_METHOD.SETCOUNTERROLLING)) {
                #region SETCOUNTERROLLING
                SetCounterRollingRt _rt = new SetCounterRollingRt();
                SetCounterRollingRp _rp = new SetCounterRollingRp();
                long _tmpRollTranRID = 0;
                long _tmpRollTranDtlRID = 0;

                // Step 11, SetCounterRolling
                _stepIncluded.Clear();
                _stepIncluded.AddRange(new List<long> { 11 });

                __retryUtil.Run(11, _stepIncluded, () => {
                    try {
                        _rt = JsonConvert.DeserializeObject<SetCounterRollingRt>(pOfflineTranData.wParams);
                        _rt.bIsOffline = false; // Running in online status

                        _rp = _rollingRepository.SetCounterRolling(_rt);

                        if (_rp.ErrCode > 0) {
                            throw new Exception(_errMsg);
                        }
                    } catch (Exception _ex) {
                        LogUtil.Log(LogType.Error, _ex);
                        IsFailedExecution = true;
                        Output = _ex.ToString();
                        __retryUtil.SetCurrentStepFailed(_ex.ToString(), _tmpRetryParamsDict); // Change status to failed
                    }
                }, pOfflineTranData.wDtlRowID);

                if (!IsFailedExecution) {
                    // Step 12, SetRolling_Offline_Sync
                    _stepIncluded.Clear();
                    _stepIncluded.AddRange(new List<long> { 12 });

                    // Recover parameter before exception occurred.
                    if (_stepIncluded.Contains(__retryUtil.CurrentStep.wOfflineStepRID) &&
                        long.TryParse(__retryUtil.ParamDict["pRollTranDtlRID"], out _tmpRollTranDtlRID) &&
                        long.TryParse(__retryUtil.ParamDict["pRollTranRID"], out _tmpRollTranRID) &&
                        long.TryParse(__retryUtil.ParamDict["pRIDInHQForLaterUse"], out _tmpRIDInHQForLaterUse)) {
                        _isContained = true;
                    }

                    __retryUtil.Run(12, _stepIncluded, () => {
                        try {
                            SetRolling_Offline_SyncRt _offlineRt = new SetRolling_Offline_SyncRt() {
                                pParamUpdateXMLStr = pOfflineTranData.wParamsUpdate,
                                pCompNo = MasterCompNo,
                                pOfflineDtlRID = pOfflineTranData.wDtlRowID
                            };

                            if (_isContained) {
                                _offlineRt.pRollTranDtlRID = _tmpRollTranDtlRID;
                                _offlineRt.pRollTranRID = _tmpRollTranRID;
                            } else {
                                _tmpRIDInHQForLaterUse = _rp.wRollTranDtlRID ?? 0;
                                _offlineRt.pRollTranDtlRID = _rp.wRollTranDtlRID ?? 0;
                                _offlineRt.pRollTranRID = _rp.wRollTranRID ?? 0;
                            }

                            // Set retry parameters
                            _tmpRetryParamsDict.Add("pRollTranDtlRID", _offlineRt.pRollTranDtlRID.ToString());
                            _tmpRetryParamsDict.Add("pRollTranRID", _offlineRt.pRollTranRID.ToString());
                            _tmpRetryParamsDict.Add("pRIDInHQForLaterUse", _tmpRIDInHQForLaterUse.ToString());

                            __repository.SetRolling_Offline_Sync(_offlineRt, ref _errCode, ref _errMsg);

                            if (_errCode > 0) {
                                throw new Exception(_errMsg);
                            }
                        } catch (Exception _ex) {
                            LogUtil.Log(LogType.Error, _ex);
                            IsFailedExecution = true;
                            Output = _ex.ToString();
                            __retryUtil.SetCurrentStepFailed(_ex.ToString(), _tmpRetryParamsDict); // Change status to failed
                        }
                    }, pOfflineTranData.wDtlRowID);

                    pRIDInHQForLaterUse = _tmpRIDInHQForLaterUse;
                }
                #endregion SETCOUNTERROLLING
            } else if (pOfflineTranData.wDtlType.EndsWith(OFFLINE_TRAN_METHOD.EROLLTRANRECORDINSERTXML)) {
                #region EROLLTRANRECORDINSERTXML
                ERollTranRecordInsertXMLRp _rp = new ERollTranRecordInsertXMLRp();

                // Step 11, ERollTranRecordInsertXML
                _stepIncluded.Clear();
                _stepIncluded.AddRange(new List<long> { 11 });

                __retryUtil.Run(11, _stepIncluded, () => {
                    try {
                        ERollTranRecordInsertXMLRt _rt = JsonConvert.DeserializeObject<ERollTranRecordInsertXMLRt>(pOfflineTranData.wParams);
                        _rt.bIsOffline = false; // Running in online status

                        _rp = _rollingRepository.ERollTranRecordInsertXML(_rt);

                        if (_rp.ErrCode > 0) {
                            throw new Exception(_errMsg);
                        }
                    } catch (Exception _ex) {
                        LogUtil.Log(LogType.Error, _ex);
                        IsFailedExecution = true;
                        Output = _ex.ToString();
                        __retryUtil.SetCurrentStepFailed(_ex.ToString(), _tmpRetryParamsDict); // Change status to failed
                    }
                }, pOfflineTranData.wDtlRowID);

                if (!IsFailedExecution) {
                    long _tmpRollTranRID = 0;
                    long _tmpRollTranDtlRID = 0;

                    // Step 12, SetRolling_Offline_Sync
                    _stepIncluded.Clear();
                    _stepIncluded.AddRange(new List<long> { 12 });

                    // Recover parameter before exception occurred.
                    if (_stepIncluded.Contains(__retryUtil.CurrentStep.wOfflineStepRID) &&
                        long.TryParse(__retryUtil.ParamDict["pRollTranDtlRID"], out _tmpRollTranDtlRID) &&
                        long.TryParse(__retryUtil.ParamDict["pRollTranRID"], out _tmpRollTranRID) &&
                        long.TryParse(__retryUtil.ParamDict["pRIDInHQForLaterUse"], out _tmpRIDInHQForLaterUse)) {
                        _isContained = true;
                    }

                    __retryUtil.Run(12, _stepIncluded, () => {
                        try {
                            SetRolling_Offline_SyncRt _offlineRt = new SetRolling_Offline_SyncRt() {
                                pParamUpdateXMLStr = pOfflineTranData.wParamsUpdate,
                                pCompNo = MasterCompNo,
                                pRollTranDtlRID = _rp.wRollTranDtlRID ?? 0,
                                pRollTranRID = _rp.wRollTranRID ?? 0,
                                pOfflineDtlRID = pOfflineTranData.wDtlRowID
                            };

                            if (_isContained) {
                                _offlineRt.pRollTranDtlRID = _tmpRollTranDtlRID;
                                _offlineRt.pRollTranRID = _tmpRollTranRID;
                            } else {
                                _tmpRIDInHQForLaterUse = _rp.wRollTranDtlRID ?? 0;
                                _offlineRt.pRollTranDtlRID = _rp.wRollTranDtlRID ?? 0;
                                _offlineRt.pRollTranRID = _rp.wRollTranRID ?? 0;
                            }

                            // Set retry parameters
                            _tmpRetryParamsDict.Add("pRollTranDtlRID", _offlineRt.pRollTranDtlRID.ToString());
                            _tmpRetryParamsDict.Add("pRollTranRID", _offlineRt.pRollTranRID.ToString());
                            _tmpRetryParamsDict.Add("pRIDInHQForLaterUse", _tmpRIDInHQForLaterUse.ToString());

                            __repository.SetRolling_Offline_Sync(_offlineRt, ref _errCode, ref _errMsg);

                            if (_errCode > 0) {
                                throw new Exception(_errMsg);
                            }
                        } catch (Exception _ex) {
                            LogUtil.Log(LogType.Error, _ex);
                            IsFailedExecution = true;
                            Output = _ex.ToString();
                            __retryUtil.SetCurrentStepFailed(_ex.ToString(), _tmpRetryParamsDict); // Change status to failed
                        }
                    }, pOfflineTranData.wDtlRowID);

                    pRIDInHQForLaterUse = _tmpRIDInHQForLaterUse;
                }
                #endregion EROLLTRANRECORDINSERTXML
            } else if (pOfflineTranData.wDtlType.EndsWith(OFFLINE_TRAN_METHOD.SETTRANSFERSMS)) {
                #region SETTRANSFERSMS
                // Step 11, SetTransferSMS
                _stepIncluded.Clear();
                _stepIncluded.AddRange(new List<long> { 11 });

                // Recover parameter before exception occurred.
                if (_stepIncluded.Contains(__retryUtil.CurrentStep.wOfflineStepRID) && long.TryParse(__retryUtil.ParamDict["pRIDInHQForLaterUse"], out _tmpRIDInHQForLaterUse)) {
                    _isContained = true;
                }

                __retryUtil.Run(11, _stepIncluded, () => {
                    try {
                        // Set retry parameters
                        _tmpRetryParamsDict.Add("pRIDInHQForLaterUse", _tmpRIDInHQForLaterUse.ToString());

                        SetTransferSMS(pOfflineTranData, _tmpRIDInHQForLaterUse);
                    } catch (Exception _ex) {
                        LogUtil.Log(LogType.Error, _ex);
                        IsFailedExecution = true;
                        Output = _ex.ToString();
                        __retryUtil.SetCurrentStepFailed(_ex.ToString(), _tmpRetryParamsDict); // Change status to failed
                    }
                }, pOfflineTranData.wDtlRowID);
                #endregion SETTRANSFERSMS
            } else if (pOfflineTranData.wDtlType.EndsWith(OFFLINE_TRAN_METHOD.SETCOUNTERROLLINGCHECKOUT)) {
                #region SETCOUNTERROLLINGCHECKOUT
                // Step 11, SetCounterRollingCheckOut
                _stepIncluded.Clear();
                _stepIncluded.AddRange(new List<long> { 11 });

                __retryUtil.Run(11, _stepIncluded, () => {
                    try {
                        SetCounterRollingCheckOutRt _rt = JsonConvert.DeserializeObject<SetCounterRollingCheckOutRt>(pOfflineTranData.wParams);
                        long _tranNo = 0;
                        string _tranNoStr = _rt.pRollingXML.Select(q => q.wRollTranNo).FirstOrDefault();
                        long _onlineTranNo = 0;

                        //Get back online tranNo first
                        if (long.TryParse(_tranNoStr, out _tranNo)) {
                            _mapLst = GetOfflineTranDtlMappingLst(pOfflineTranData.wCompNo, _tranNo);
                            _onlineTranNo = _mapLst.Select(q => q.wOnlineRID).FirstOrDefault();

                            if (_mapLst != null && _mapLst.Count() > 0) {
                                _rt.bIsOffline = false; // Running in online status

                                _rt.pRollingXML.Select(q => {
                                    q.wRollTranNo = _onlineTranNo.ToString();
                                    return q;
                                }).ToList();

                                SetCounterRollingCheckOutRp _rp = new SetCounterRollingCheckOutRp();

                                _rp = _rollingRepository.SetCounterRollingCheckOut(_rt);

                                if (_errCode > 0) {
                                    throw new Exception(_errMsg);
                                }
                            }
                        }
                    } catch (Exception _ex) {
                        LogUtil.Log(LogType.Error, _ex);
                        IsFailedExecution = true;
                        Output = _ex.ToString();
                        __retryUtil.SetCurrentStepFailed(_ex.ToString(), _tmpRetryParamsDict); // Change status to failed
                    }
                }, pOfflineTranData.wDtlRowID);
                #endregion SETCOUNTERROLLINGCHECKOUT
            } else if (pOfflineTranData.wDtlType.EndsWith(OFFLINE_TRAN_METHOD.SETCOUNTERBALV3)) {
                #region SETCOUNTERBALV3
                SetCounterBalV3Rp _rp = new SetCounterBalV3Rp();

                // Step 11, SetCounterBalV3
                _stepIncluded.Clear();
                _stepIncluded.AddRange(new List<long> { 11 });

                __retryUtil.Run(11, _stepIncluded, () => {
                    try {
                        SetCounterBalV3Rt _rt = JsonConvert.DeserializeObject<SetCounterBalV3Rt>(pOfflineTranData.wParams);
                        _rt.bIsOffline = false; // Running in online status

                        _rp = _rollingRepository.SetCounterBalV3(_rt);

                        if (_rp.ErrCode > 0) {
                            throw new Exception(_errMsg);
                        }
                    } catch (Exception _ex) {
                        LogUtil.Log(LogType.Error, _ex);
                        IsFailedExecution = true;
                        Output = _ex.ToString();
                        __retryUtil.SetCurrentStepFailed(_ex.ToString(), _tmpRetryParamsDict); // Change status to failed
                    }
                }, pOfflineTranData.wDtlRowID);

                if (!IsFailedExecution) {
                    long _tmpCounterBalRID = 0;

                    // Step 12, SetCounterBalV3_Offline_Sync
                    _stepIncluded.Clear();
                    _stepIncluded.AddRange(new List<long> { 12 });

                    // Recover parameter beore exception occurred.
                    if (_stepIncluded.Contains(__retryUtil.CurrentStep.wOfflineStepRID) && long.TryParse(__retryUtil.ParamDict["pCounterBalRID"], out _tmpCounterBalRID)) {
                        _isContained = true;
                    }

                    __retryUtil.Run(12, _stepIncluded, () => {
                        try {
                            SetCounterBalV3_Offline_SyncRt _offlineRt = new SetCounterBalV3_Offline_SyncRt() {
                                pParamUpdateXMLStr = pOfflineTranData.wParamsUpdate,
                                pCompNo = MasterCompNo,
                                pOfflineDtlRID = pOfflineTranData.wDtlRowID
                            };
                            long _counterBalRID;

                            _offlineRt.pCounterBalRID = _isContained ? _tmpCounterBalRID : _rp.wLst.Select(q => long.TryParse(q.RowID, out _counterBalRID) ? _counterBalRID : 0).FirstOrDefault();

                            // Set retry parameters
                            _tmpRetryParamsDict.Add("pCounterBalRID", _offlineRt.pCounterBalRID.ToString());

                            __repository.SetCounterBalV3_Offline_Sync(_offlineRt, ref _errCode, ref _errMsg);

                            if (_errCode > 0) {
                                throw new Exception(_errMsg);
                            }
                        } catch (Exception _ex) {
                            LogUtil.Log(LogType.Error, _ex);
                            IsFailedExecution = true;
                            Output = _ex.ToString();
                            __retryUtil.SetCurrentStepFailed(_ex.ToString(), _tmpRetryParamsDict); // Change status to failed
                        }
                    }, pOfflineTranData.wDtlRowID);
                }
                #endregion SETCOUNTERBALV3
            } else if (pOfflineTranData.wDtlType.EndsWith(OFFLINE_TRAN_METHOD.SETCOUNTERBALDTL)) {
                #region SETCOUNTERBALDTL
                SetCountbalDtlRp _rp = new SetCountbalDtlRp();

                // Step 11, SetCounterBalDtl
                _stepIncluded.Clear();
                _stepIncluded.AddRange(new List<long> { 11 });

                __retryUtil.Run(11, _stepIncluded, () => {
                    try {
                        SetCounterBalDtlRt _rt = JsonConvert.DeserializeObject<SetCounterBalDtlRt>(pOfflineTranData.wParams);
                        _rt.bIsOffline = false; // Running in online status

                        _rp = _rollingRepository.SetCounterBalDtl(_rt);

                        if (_rp.ErrCode > 0) {
                            throw new Exception(_errMsg);
                        }
                    } catch (Exception _ex) {
                        LogUtil.Log(LogType.Error, _ex);
                        IsFailedExecution = true;
                        Output = _ex.ToString();
                        __retryUtil.SetCurrentStepFailed(_ex.ToString(), _tmpRetryParamsDict); // Change status to failed
                    }
                }, pOfflineTranData.wDtlRowID);

                if (!IsFailedExecution) {
                    long _tmpCounterBalDtlRID = 0;

                    // Step 12, SetCounterBalDtl_Offline_Sync
                    _stepIncluded.Clear();
                    _stepIncluded.AddRange(new List<long> { 12 });

                    // Recover parameters before exception occurred.
                    if (_stepIncluded.Contains(__retryUtil.CurrentStep.wOfflineStepRID) && long.TryParse(__retryUtil.ParamDict["pCounterBalDtlRID"], out _tmpCounterBalDtlRID)) {
                        _isContained = true;
                    }

                    __retryUtil.Run(12, _stepIncluded, () => {
                        try {
                            SetCounterBalDtl_Offline_SyncRt _offlineRt = new SetCounterBalDtl_Offline_SyncRt() {
                                pParamUpdateXMLStr = pOfflineTranData.wParamsUpdate,
                                pCompNo = MasterCompNo,
                                pOfflineDtlRID = pOfflineTranData.wDtlRowID
                            };

                            _offlineRt.pCounterBalDtlRID = _isContained ? _tmpCounterBalDtlRID : _rp.wData;

                            // Set retry parameters
                            _tmpRetryParamsDict.Add("pCounterBalDtlRID", _offlineRt.pCounterBalDtlRID.ToString());

                            __repository.SetCounterBalDtl_Offline_Sync(_offlineRt, ref _errCode, ref _errMsg);

                            if (_errCode > 0) {
                                throw new Exception(_errMsg);
                            }
                        } catch (Exception _ex) {
                            LogUtil.Log(LogType.Error, _ex);
                            IsFailedExecution = true;
                            Output = _ex.ToString();
                            __retryUtil.SetCurrentStepFailed(_ex.ToString(), _tmpRetryParamsDict); // Change status to failed
                        }
                    }, pOfflineTranData.wDtlRowID);
                }
                #endregion SETCOUNTERBALDTL
            } else if (pOfflineTranData.wDtlType.EndsWith(OFFLINE_TRAN_METHOD.SETCOUNTERBALAUDIT)) {
                #region SETCOUNTERBALAUDIT
                RollingService.SetBaseRp _rp = new RollingService.SetBaseRp();

                // Step 11, SetCounterBalAuditV2
                _stepIncluded.Clear();
                _stepIncluded.AddRange(new List<long> { 11 });

                __retryUtil.Run(11, _stepIncluded, () => {
                    try {
                        SetCounterBalAuditV2Rt _rt = JsonConvert.DeserializeObject<SetCounterBalAuditV2Rt>(pOfflineTranData.wParams);
                        _rt.bIsOffline = false; // Running in online status

                        _rp = _rollingRepository.SetCounterBalAuditV2(_rt);

                        if (_rp.ErrCode > 0) {
                            throw new Exception(_errMsg);
                        }
                    } catch (Exception _ex) {
                        LogUtil.Log(LogType.Error, _ex);
                        IsFailedExecution = true;
                        Output = _ex.ToString();
                        __retryUtil.SetCurrentStepFailed(_ex.ToString(), _tmpRetryParamsDict); // Change status to failed
                    }
                }, pOfflineTranData.wDtlRowID);

                if (!IsFailedExecution) {
                    long _tmpCounterBalAuditRID = 0;

                    // Step 12, SetCounterBalAudit_Offline_Sync
                    _stepIncluded.Clear();
                    _stepIncluded.AddRange(new List<long> { 12 });

                    // Recover parameter before exception occurred.
                    if (_stepIncluded.Contains(__retryUtil.CurrentStep.wOfflineStepRID) && long.TryParse(__retryUtil.ParamDict["pCounterBalAuditRID"], out _tmpCounterBalAuditRID)) {
                        _isContained = true;
                    }

                    __retryUtil.Run(12, _stepIncluded, () => {
                        try {
                            SetCounterBalAudit_Offline_SyncRt _offlineRt = new SetCounterBalAudit_Offline_SyncRt() {
                                pParamUpdateXMLStr = pOfflineTranData.wParamsUpdate,
                                pCompNo = MasterCompNo,
                                pCounterBalAuditRID = _rp.ReturnRowIDList.FirstOrDefault(),
                                pOfflineDtlRID = pOfflineTranData.wDtlRowID
                            };

                            _offlineRt.pCounterBalAuditRID = _isContained ? _tmpCounterBalAuditRID : _rp.ReturnRowIDList.FirstOrDefault();

                            _tmpRetryParamsDict.Add("pCounterBalAuditRID", _offlineRt.pCounterBalAuditRID.ToString());

                            __repository.SetCounterBalAudit_Offline_Sync(_offlineRt, ref _errCode, ref _errMsg);

                            if (_errCode > 0) {
                                throw new Exception(_errMsg);
                            }
                        } catch (Exception _ex) {
                            LogUtil.Log(LogType.Error, _ex);
                            IsFailedExecution = true;
                            Output = _ex.ToString();
                            __retryUtil.SetCurrentStepFailed(_ex.ToString(), _tmpRetryParamsDict); // Change status to failed
                        }
                    }, pOfflineTranData.wDtlRowID);
                }
                #endregion SETCOUNTERBALAUDIT
            }
        }

        private void GetIIS() {
            try {
                char _isOnline = this.wIsOnline;
                List<GetIISResult> _rtn = new List<GetIISResult>();
                _rtn = __repository.GetIIS(this.RowID);

                if (_rtn != null && _rtn.Count() > 0) {
                    _isOnline = _rtn.Select(q => q.wIsOnline).FirstOrDefault();
                    if (this.wIsOnline != _isOnline) {
                        //Resume Batch after recovery
                        if (this.wIsOnline == 'N' && _isOnline == 'Y') {
                            __isFirstTimeFailed = true;
                            OfflineTranBatchData = null;
                            NotifyPropertyChanged("OfflineTranBatchData");
                        }

                        this.wIsOnline = _isOnline;
                        NotifyPropertyChanged("wIsOnline");
                    }
                }
            } catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
            }
        }

        private List<GetOfflineOALstResult> GetOfflineOALst(long? pBatchID) {
            List<GetOfflineOALstResult> _result = new List<GetOfflineOALstResult>();
            try {
                RequestModels.GetOfflineOALstRt _rt = new RequestModels.GetOfflineOALstRt() {
                    pRowID = 0,
                    pStatus = null,
                    pOARefNo = string.Empty,
                    pRefNo = string.Empty,
                    pUpdDt = DateTime.MinValue,
                    pBatchID = pBatchID
                };

                _result = __repository.GetOfflineOALst(_rt);
            } catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
            }

            return _result;
        }

        private GetOfflineTranBatchLstResult GetOfflineTranBatch(long? pBatchRID) {
            GetOfflineTranBatchLstResult _result = new GetOfflineTranBatchLstResult();
            try {
                GetOfflineTranBatchRt _rt = new GetOfflineTranBatchRt() {
                    pRowID = pBatchRID ?? 0
                };
                List<GetOfflineTranBatchResult> _rtn = new List<GetOfflineTranBatchResult>();

                _rtn = __repository.GetOfflineTranBatch(_rt);
                if (_rtn != null && _rtn.Count() > 0) {
                    _result = _rtn.Select(q => q.CastWithPropertyNames<GetOfflineTranBatchLstResult>()).FirstOrDefault();
                }
            } catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
            }

            return _result;
        }

        private GetOfflineTranBatchLstResult GetOfflineTranBatchLst(long pBatchRID = 0) {
            GetOfflineTranBatchLstResult _result = new GetOfflineTranBatchLstResult();
            try {
                GetOfflineTranBatchLstRt _rt = new GetOfflineTranBatchLstRt() {
                    pRowID = pBatchRID
                };
                List<GetOfflineTranBatchLstResult> _rtn = new List<GetOfflineTranBatchLstResult>();

                _rtn = __repository.GetOfflineTranBatchLst(_rt);
                if (_rtn != null && _rtn.Count() > 0) {
                    _result = _rtn.FirstOrDefault();
                }
            } catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
            }
            return _result;
        }

        private List<GetOfflineTranDtlMappingLstResult> GetOfflineTranDtlMappingLst(int? pCompNo, long? pOfflineRID = 0, string pMappingStr = "", long? pOnlineRID = 0) {
            List<GetOfflineTranDtlMappingLstResult> _lst = new List<GetOfflineTranDtlMappingLstResult>();
            try {
                GetOfflineTranDtlMappingLstRt _rt = new GetOfflineTranDtlMappingLstRt() {
                    pCompNo = pCompNo,
                    pOfflineRID = pOfflineRID,
                    pMappingStr = pMappingStr,
                    pOnlineRID = pOnlineRID
                };

                _lst = __repository.GetOfflineTranDtlMappingLst(_rt);
            } catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
            }
            return _lst;
        }

        private List<GetOfflineTranLstResult> GetOfflineTranLst(long? pRowID) {
            List<GetOfflineTranLstResult> _lst = new List<GetOfflineTranLstResult>();
            try {
                GetOfflineTranLstRt _rt = new GetOfflineTranLstRt() {
                    pRowID = pRowID,
                    pCompNo = wCompNo
                };

                _lst = __repository.GetOfflineTranLst(_rt);
            } catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
            }

            return _lst;
        }

        private void MatchUpOA() {
            try {
                int? _errCode = 0;
                string _msg = string.Empty;
                Dictionary<string, string> _dict = new Dictionary<string, string>();
                DateTime _failedDateTime = DateTime.UtcNow.AddHours(8);

                CheckOfflineOARt _rt = new CheckOfflineOARt() {
                    pLastOfflineDateTime = OfflineTranBatchData.wOfflineDateTime,
                    pCompNo = wCompNo,
                    pMainCompNo = MasterCompNo
                };

                List<CheckOfflineOAResult> _rtn = new List<CheckOfflineOAResult>();

                _rtn = __repository.CheckOfflineOA(_rt, ref _errCode, ref _msg);

                if (_errCode == 0) {
                    // Update OA Finished.
                    LstOfflineOALstResult.Select(q => { q.wStatus = 'C'; return q; }).ToList();
                    SetOfflineOA(LstOfflineOALstResult, "U");
                } else {
                    if (_rtn != null || _rtn.Count() > 0) {
                        // Find out which rows have problem
                        LstOfflineOALstResult.Where(q => _rtn.Any(x => x.RowID == q.RowID)).Select(q => {
                            q.wStatus = 'P';
                            q.wUpdDt = _failedDateTime;
                            return q;
                        }).ToList();

                        // Update HQ some OA failed.
                        SetOfflineOA(LstOfflineOALstResult, "U");

                        // Update company some OA failed.
                        string _pXMLStr = Transform.ToXML<CheckOfflineOAResult>(_rtn).InnerXml;

                        _dict.Add("failed_oa_list_str", _pXMLStr);
                        _dict.Add("batch_id", OfflineTranBatchData.RowID.ToString());
                        _dict.Add("comp_no", wCompNo.ToString());
                        _dict.Add("failed_datetime", _failedDateTime.ToString(ConstantString.STR_DATETIME_LONG));

                        PostOfflineDataFromComp<string>(SETFAILEDOAREQUEST, _dict);
                    }

                    throw new Exception(_msg);
                }
            } catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                Output = _ex.ToString();
                IsFailedExecution = true;

                // Set retry parameters
                if (LstOfflineOALstResult != null && LstOfflineOALstResult.Count() > 0)
                    __retryParamsDict["upd_dt"] = LstOfflineOALstResult.Max(q => q.wUpdDt).ToString(ConstantString.STR_DATETIME_LONG);

                __retryUtil.SetCurrentStepFailed(_ex.ToString(), __retryParamsDict); // Change status to failed
            }
        }

        private void NotifyPropertyChanged(String info) {
            PropertyChanged?.Invoke(this, new PropertyChangedEventArgs(info));
        }

        /// <summary>
        /// Post a request to perform GetOfflineTranBatchLst, GetOfflineTranLst, GetOfflineTranLst, GetOfflineTranLogLst.
        /// </summary>
        /// <typeparam name="T">Type</typeparam>
        /// <param name="pEndpoint">Company function endpoint</param>
        /// <param name="pRowID">RowID to filter and get latest record</param>
        /// <returns></returns>
        private List<T> PostOfflineDataFromComp<T>(string pEndpoint, Dictionary<string, string> pDict) {
            string _endpoint = string.Empty;
            string _JSONStr = string.Empty;
            string _params = string.Empty;
            List<T> _lstOfflineData = new List<T>();

            if (!string.IsNullOrEmpty(wAddress)) {
                try {
                    _params = Utils.CreateFormattedPostRequest(pDict);
                    //Changed localhost to offline company
                    _endpoint = pEndpoint.Replace(DEFAULTENDPOINT, wAddress); // temporary add parameters after the url
                    //_endpoint = pEndpoint; // temporary add parameters after the url

                    //Post a GetOfflineTranBatchLst request to offline company
                    _JSONStr = Utils.PostDataToRESTSimple(_endpoint, _params);
                    if (!_JSONStr.StartsWith("[Err]") && !_JSONStr.Equals("\"OK\"")) {
                        _lstOfflineData = JsonConvert.DeserializeObject<List<T>>(_JSONStr);
                    } else if (pEndpoint != CLEARROLLSMARY_OFFLINEREQUEST && _JSONStr.StartsWith("[Err]")) {
                        throw new Exception(_JSONStr);
                    } else if (_JSONStr.StartsWith("[Err]")) {
                        Thread.Sleep(2000); // Clear RollsMary_Offline failed, then wait for 2 seconds, and then clear again.
                        PostOfflineDataFromComp<string>(pEndpoint, pDict);
                    }
                } catch (Exception _ex) {
                    LogUtil.Log(LogType.Error, _ex);
                    IsFailedExecution = true;
                    Output = _ex.ToString();
                    __retryUtil.SetCurrentStepFailed(_ex.ToString(), __retryParamsDict); // Change status to failed
                }
            }

            return _lstOfflineData;
        }

        private void RunOAProc(ref long? _maxRowID) {
            Dictionary<string, string> _dict = new Dictionary<string, string>();
            List<long> _stepIncluded = new List<long>();
            long? _maxRowIDTmp = _maxRowID;

            IsOARecordStillExisted = true;
            //Start OA....
            do {
                _dict.Clear();
                _dict.Add("row_id", _maxRowIDTmp.ToString());
                _dict.Add("batch_id", OfflineTranBatchData.RowID.ToString()); // Only get OA records in this batch
                _dict.Add("upd_dt", DateTime.MinValue.ToString(ConstantString.STR_DATETIME_LONG)); // New added parameter 2018/06/01 for retry filtering

                // Set retry parameters
                __retryParamsDict.Clear();
                __retryParamsDict = _dict;

                // Step 3, Post a request GETOFFLINEOALSTREQUEST
                _stepIncluded.Clear();
                _stepIncluded.AddRange(new List<long> { 3, 4, 5 });

                // Recover parameter before exception occurred
                if (_stepIncluded.Contains(__retryUtil.CurrentStep.wOfflineStepRID)) {
                    _dict.Clear();
                    _dict = __retryUtil.ParamDict;
                }

                __retryUtil.Run(3, _stepIncluded, () => {
                    LstOfflineOALstResult = PostOfflineDataFromComp<GetOfflineOALstResult>(GETOFFLINEOALSTREQUEST, _dict);
                });

                IsOARecordStillExisted = (LstOfflineOALstResult != null && LstOfflineOALstResult.Count() > 0);
                if (!IsOARecordStillExisted)
                    continue;

                //Reset the flag that transactions are still existed because an OA record is found.
                IsTranStillExisted = true;

                // Step 4, Save OA records in HQ first
                _stepIncluded.Clear();
                _stepIncluded.AddRange(new List<long> { 4, 5 });
                __retryUtil.Run(4, _stepIncluded, () => {
                    SetOfflineOA(LstOfflineOALstResult, "I");
                });

                // Refresh the OA line
                GetOfflineOALst(OfflineTranBatchData.RowID);

                // Step 5, Match OA
                _stepIncluded.Clear();
                _stepIncluded.AddRange(new List<long> { 5 });
                __retryUtil.Run(5, _stepIncluded, () => {
                    MatchUpOA();
                });

                _maxRowID = LstOfflineOALstResult.Max(q => q.RowID); // Look for latest data by new row id
            } while (IsOARecordStillExisted && !IsFailedExecution);
            // End OA....
        }

        /// <summary>
        /// The main logic of IISMonitor
        /// !!!!!Cautious!!!!!
        /// Changing the flow below must change mOfflineStep as well
        /// !!!!!Cautious!!!!!
        /// </summary>
        /// <param name="state"></param>
        //private void RunTimerTask_Original(object state) {
        //    char _wOnlineCopy = wIsOnline;
        //    long? _maxRowIDForTran = 0;
        //    long? _batchRID = 0;
        //    long? _maxRowIDForOA = 0;
        //    int? _syncCnt = 0; // Just for debug
        //    List<GetOfflineTranBatchLstResult> _lstOfflineTranBatchLstResult = new List<GetOfflineTranBatchLstResult>();
        //    Dictionary<string, string> _dict = new Dictionary<string, string>();
        //    DateTime _startSyncDateTime;
        //    DateTime _endSyncDateTime;

        //    //Used to Debug
        //    Console.WriteLine("Thread {0}, Comp {1}", Thread.CurrentThread.ManagedThreadId, wCompNo);

        //    //Only previous task is finished can continue
        //    //DONOT use exclusive lock!!!!!!!!!!!
        //    //if (!__isRunning && Monitor.TryEnter(_lockObj) && !IsFailedExecution) {
        //    if (!__isRunning && !IsFailedExecution) {
        //        __isRunning = true;

        //        try {
        //            //Any notification of online status from HQ
        //            if (!IsHQ)
        //                GetIIS();

        //            DoPing();

        //            if (IsHQ) {
        //                //Status is changed from offline to online
        //                if (wIsOnline == 'Y' && _wOnlineCopy != wIsOnline) {
        //                    wIsOnline = '-'; // Status is online but synchronizing...
        //                    NotifyPropertyChanged("wIsOnline");

        //                    //GetOfflineTranBatchLst from company
        //                    _dict.Add("row_id", "0");
        //                    _lstOfflineTranBatchLstResult = PostOfflineDataFromComp<GetOfflineTranBatchLstResult>(GETOFFLINETRANBATCHLSTREQUEST, _dict);

        //                    if (_lstOfflineTranBatchLstResult != null && _lstOfflineTranBatchLstResult.Count() > 0) {
        //                        _startSyncDateTime = DateTime.UtcNow.AddHours(8);
        //                        SetOfflineTranBatch(_lstOfflineTranBatchLstResult, "I", ref _batchRID);
        //                        OfflineTranBatchData = _lstOfflineTranBatchLstResult.FirstOrDefault();
        //                        OfflineTranBatchData.wStartSyncDateTime = _startSyncDateTime;

        //                        //Update Interface
        //                        NotifyPropertyChanged("OfflineTranBatchData");

        //                        IsTranStillExisted = true;
        //                        //Repeat calling API, synchronizing until no offline records found
        //                        //Start Transaction....
        //                        do {
        //                            //Repeat calling OA record first
        //                            RunOAProc(ref _maxRowIDForOA);

        //                            //GetOfflineTranLst from company
        //                            if (!IsFailedExecution) {
        //                                // Get Offline Tran & Dtl
        //                                _dict.Clear();
        //                                _dict.Add("row_id", _maxRowIDForTran.ToString());
        //                                _dict.Add("comp_no", wCompNo.ToString());
        //                                LstOfflineTranLstResult = PostOfflineDataFromComp<GetOfflineTranLstResult>(GETOFFLINETRANLSTREQUEST, _dict);
        //                                // Get Mapping
        //                                LstOfflineTranDtlMappingResult = PostOfflineDataFromComp<GetOfflineTranDtlMappingLstResult>(GETOFFLINETRANDTLMAPPINGLSTREQUEST, _dict);

        //                                //Find the number of records
        //                                IsTranStillExisted = (LstOfflineTranLstResult != null && LstOfflineTranLstResult.Count() > 0);
        //                                //Exit and finish syncing if no records
        //                                if (!IsTranStillExisted) {
        //                                    // Check OA record again before leave.
        //                                    RunOAProc(ref _maxRowIDForOA);

        //                                    // IsTranStillExisted will be true if OA records have found again
        //                                    continue;
        //                                }

        //                                //Save records in HQ first
        //                                SetOfflineTran(LstOfflineTranLstResult, "I");
        //                                SetOfflineTranDtl(LstOfflineTranLstResult, "I");

        //                                //Save mapping in HQ first
        //                                SetOfflineTranDtlMapping(LstOfflineTranDtlMappingResult, "I");

        //                                //Refresh the line
        //                                LstOfflineTranLstResult = GetOfflineTranLst(_maxRowIDForTran);

        //                                //Update Interface
        //                                NotifyPropertyChanged("wOfflineTranCnt");
        //                                NotifyPropertyChanged("LstOfflineTranLstResult");

        //                                //Sync into HQ
        //                                SyncOfflineTran();

        //                                _maxRowIDForTran = LstOfflineTranLstResult?.Max(q => q.RowID); // Look for latest data by new row id
        //                            }

        //                            _syncCnt++;
        //                        } while (IsTranStillExisted && !IsFailedExecution);
        //                        //End Transaction....

        //                        if (!IsFailedExecution) {
        //                            //Set up online
        //                            _endSyncDateTime = DateTime.UtcNow.AddHours(8);
        //                            ChangeToOnline(_lstOfflineTranBatchLstResult, _startSyncDateTime, _endSyncDateTime);
        //                        }
        //                    }

        //                    if (!IsFailedExecution)
        //                        wIsOnline = 'Y'; //Finished synchronzing...
        //                }

        //                if (_wOnlineCopy != wIsOnline)
        //                    _wOnlineCopy = wIsOnline;

        //                SetIIS();
        //            } else {
        //                SetIIS();
        //                //Batch record is already existed, step does not be performed.
        //                if (wIsOnline != 'Y' && __isFirstTimeFailed) {
        //                    //Batch record is genereated.
        //                    __isFirstTimeFailed = false;
        //                    _lstOfflineTranBatchLstResult.Add(new GetOfflineTranBatchLstResult() { RowID = 0, wStatus = 'O', wOfflineDateTime = (DateTime)wLastOfflineDateTime, wStartSyncDateTime = null, wLastSyncDateTime = null });
        //                    SetOfflineTranBatch(_lstOfflineTranBatchLstResult, "I", ref _batchRID);
        //                    OfflineTranBatchData = GetOfflineTranBatch(_batchRID);
        //                    //Update Interface
        //                    NotifyPropertyChanged("OfflineTranBatchData");
        //                }
        //            }

        //            NotifyPropertyChanged("wIsOnline");
        //        } finally {
        //            __isRunning = false;
        //            //DONOT use exclusive lock!!!!!!!!!!!
        //            //Monitor.Exit(_lockObj);
        //        }
        //    } else {
        //        //DONOT use exclusive lock!!!!!!!!!!!
        //        //Console.WriteLine(string.Format("Unable to access to locker method within locker object, Thread Id {0}", Thread.CurrentThread.ManagedThreadId));
        //        Console.WriteLine(string.Format("Unable to access to locker method within locker object, Comp No {0}", this.wCompNo));
        //    }
        //}

        /// <summary>
        /// The main logic of IISMonitor
        /// !!!!!Cautious!!!!!
        /// Changing the flow below must change mOfflineStep as well
        /// !!!!!Cautious!!!!!
        /// </summary>
        /// <param name="state"></param>
        private void RunTimerTask(object state) {
            //Used to Debug
            Console.WriteLine("Thread {0}, Comp {1}", Thread.CurrentThread.ManagedThreadId, wCompNo);

            //Only previous task is finished can continue
            //DONOT use exclusive lock!!!!!!!!!!!
            //if (!__isRunning && Monitor.TryEnter(_lockObj) && !IsFailedExecution) {
            if (!__isRunning && !IsFailedExecution) {
                __isRunning = true;

                try {
                    //Any notification of online status from HQ
                    if (!IsHQ)
                        GetIIS();

                    DoPing();

                    if (IsHQ) {
                        DoHQ();
                    } else {
                        DoCompany();
                    }

                    NotifyPropertyChanged("wIsOnline");
                } finally {
                    if (!IsHQ || !IsFailedExecution)
                        __isRunning = false;
                    //DONOT use exclusive lock!!!!!!!!!!!
                    //Monitor.Exit(_lockObj);
                }
            } else {
                //DONOT use exclusive lock!!!!!!!!!!!
                //Console.WriteLine(string.Format("Unable to access to locker method within locker object, Thread Id {0}", Thread.CurrentThread.ManagedThreadId));
                Console.WriteLine(string.Format("Unable to access to locker method within locker object, Comp No {0}", this.wCompNo));
            }
        }

        /// <summary>
        /// Update wIsOnline, wLastCheckDateTime, wLastOfflineDateTime Only
        /// </summary>
        private void SetIIS() {
            try {
                List<GetIISResult> _lst = new List<GetIISResult>() {
                    new GetIISResult() {
                        RowID = this.RowID,
                        wAddress = this.wAddress,
                        wHQ = this.wHQ,
                        wMaster = this.wMaster,
                        wSlave = this.wSlave,
                        wStatus = this.wStatus,
                        wIsOnline = this.wIsOnline,
                        wLastCheckDateTime = this.wLastCheckDateTime,
                        wLastOfflineDateTime = this.wLastOfflineDateTime,
                        wSignalRURL = this.wSignalRURL
                    }
                };

                SetIISRt _rt = new SetIISRt() {
                    pLst = _lst
                };
                int? _errCode = null;
                string _errMsg = string.Empty;

                __repository.SetIIS(_rt, ref _errCode, ref _errMsg);

                if (_errCode > 0)
                    LogUtil.Log(LogType.Error, _errCode + " " + _errMsg);
            } catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                IsFailedExecution = true;
            }
        }

        private void SetOfflineOA(List<GetOfflineOALstResult> pLst, string pRecordState) {
            try {
                List<GetOfflineOAResult> _lst = pLst.Select(q => new GetOfflineOAResult() {
                    RowID = q.RowID,
                    wOARefNo = q.wOARefNo,
                    wCompNo = q.wCompNo,
                    wCageCodeIn = q.wCageCodeIn,
                    wTranType = q.wTranType,
                    wIOUType = q.wIOUType,
                    wDate = q.wDate,
                    wCurDateTime = q.wCurDateTime,
                    wShift = q.wShift,
                    wRefNo = q.wRefNo,
                    wCurrCode = q.wCurrCode,
                    wAmount = q.wAmount,
                    wPenaltyRtnAmount = q.wPenaltyRtnAmount,
                    wReturnType = q.wReturnType,
                    wPeriodCodeIn = q.wPeriodCodeIn,
                    wStatus = q.wStatus,
                    wRollSource = q.wRollSource,
                    wUpdBy = q.wUpdBy,
                    wUpdDt = q.wUpdDt,
                    wBatchID = q.wBatchID,
                    RecordState = pRecordState
                }).ToList();
                SetOfflineOARt _rt = new SetOfflineOARt() {
                    pCompNo = MasterCompNo,
                    pLst = _lst
                };

                int? _errCode = null;
                string _errMsg = string.Empty;

                __repository.SetOfflineOA(_rt, ref _errCode, ref _errMsg);

                if (_errCode > 0) {
                    LogUtil.Log(LogType.Error, _errCode + " " + _errMsg);
                    throw new Exception(_errMsg);
                }
            } catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                IsFailedExecution = true;
                __retryUtil.SetCurrentStepFailed(_ex.ToString(), __retryParamsDict); // Change status to failed
            }
        }

        private void SetOfflineTran(List<GetOfflineTranLstResult> pLst, string pRecordState) {
            try {
                //List<GetOfflineTranResult> _lst = pLst.Select(q => new GetOfflineTranResult() {
                //    RowID = q.RowID,
                //    wCompNo = q.wCompNo,
                //    wCageCodeIn = q.wCageCodeIn,
                //    wCurDateTime = q.wCurDateTime,
                //    wBatchID = q.wBatchID,
                //    wType = q.wType,
                //    wStatus = q.wStatus,
                //    wGuid = q.wGuid,
                //    wIsCompletedTran = q.wIsCompletedTran,
                //    RecordState = pRecordState
                //}).Distinct().ToList();

                List<GetOfflineTranResult> _lst = pLst.GroupBy(q => q.RowID).Select(q => new GetOfflineTranResult() {
                    RowID = q.First().RowID,
                    wCompNo = q.First().wCompNo,
                    wCageCodeIn = q.First().wCageCodeIn,
                    wCurDateTime = q.First().wCurDateTime,
                    wBatchID = q.First().wBatchID,
                    wType = q.First().wType,
                    wStatus = q.First().wStatus,
                    wGuid = q.First().wGuid,
                    wIsCompletedTran = q.First().wIsCompletedTran,
                    RecordState = pRecordState
                }).ToList();

                if (_lst != null && _lst.Count() > 0) {
                    RequestModels.SetOfflineTranRt _rt = new RequestModels.SetOfflineTranRt() {
                        pCompNo = MasterCompNo,
                        pLst = _lst
                    };
                    int? _errCode = null;
                    string _errMsg = string.Empty;

                    __repository.SetOfflineTran(_rt, ref _errCode, ref _errMsg);

                    if (_errCode > 0) {
                        LogUtil.Log(LogType.Error, _errCode + " " + _errMsg);
                        throw new Exception(_errMsg);
                    }
                }
            } catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                IsFailedExecution = true;
                __retryUtil.SetCurrentStepFailed(_ex.ToString()); // Change status to failed
            }
        }

        /// <summary>
        /// Companies will generate batch in local while HQ will sync companies batch
        /// </summary>
        private void SetOfflineTranBatch(List<GetOfflineTranBatchLstResult> pLst, string pRecordState, ref long? pBatchRID) {
            try {
                List<GetOfflineTranBatchResult> _lst = pLst.Select(q => new GetOfflineTranBatchResult() {
                    RowID = q.RowID,
                    wStatus = q.wStatus,
                    wOfflineDateTime = q.wOfflineDateTime,
                    wStartSyncDateTime = q.wStartSyncDateTime,
                    wLastSyncDateTime = q.wLastSyncDateTime,
                    RecordState = pRecordState
                }).ToList();
                SetOfflineTranBatchRt _rt = new SetOfflineTranBatchRt() {
                    pCompNo = MasterCompNo,
                    pLst = _lst
                };
                List<SetOfflineTranBatchResult> _rtn = new List<SetOfflineTranBatchResult>();

                int? _errCode = null;
                string _errMsg = string.Empty;

                _rtn = __repository.SetOfflineTranBatch(_rt, ref pBatchRID, ref _errCode, ref _errMsg);

                if (_errCode > 0) {
                    LogUtil.Log(LogType.Error, _errCode + " " + _errMsg);
                    throw new Exception(_errMsg);
                }
            } catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                IsFailedExecution = true;
                if (IsHQ)
                    __retryUtil.SetCurrentStepFailed(_ex.ToString(), __retryParamsDict); // Change status to failed
            }
        }

        private void SetOfflineTranDtl(List<GetOfflineTranLstResult> pLst, string pRecordState) {
            try {
                List<GetOfflineTranDtlResult> _lst = pLst.Select(q => new GetOfflineTranDtlResult() {
                    RowID = q.wDtlRowID,
                    wTranRID = q.RowID,
                    wType = q.wDtlType,
                    wParams = q.wParams,
                    wParamsUpdate = q.wParamsUpdate,
                    wSeq = q.wSeq,
                    wStatus = q.wDtlStatus,
                    wRemark = q.wRemark,
                    RecordState = pRecordState
                }).ToList();

                if (_lst != null && _lst.Count() > 0) {
                    SetOfflineTranDtlRt _rt = new SetOfflineTranDtlRt() {
                        pCompNo = MasterCompNo,
                        pLst = _lst
                    };
                    int? _errCode = null;
                    string _errMsg = string.Empty;

                    __repository.SetOfflineTranDtl(_rt, ref _errCode, ref _errMsg);

                    if (_errCode > 0) {
                        LogUtil.Log(LogType.Error, _errCode + " " + _errMsg);
                        throw new Exception(_errMsg);
                    }
                }
            } catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                IsFailedExecution = true;
                __retryUtil.SetCurrentStepFailed(_ex.ToString()); // Change status to failed
            }
        }

        private void SetOfflineTranDtlMapping(List<GetOfflineTranDtlMappingLstResult> pLst, string pRecordState) {
            try {
                List<GetOfflineTranDtlMappingResult> _lst = pLst.Select(q => new GetOfflineTranDtlMappingResult() {
                    RowID = q.RowID,
                    wHeadTranDtlRID = q.wHeadTranDtlRID,
                    wTailTranDtlRID = q.wTailTranDtlRID,
                    wTableName = q.wTableName,
                    wOfflineRID = q.wOfflineRID,
                    wMappingStr = q.wMappingStr,
                    wOnlineRID = q.wOnlineRID,
                    wIsDeleted = q.wIsDeleted,
                    RecordState = pRecordState
                }).ToList();

                if (_lst != null && _lst.Count() > 0) {
                    SetOfflineTranDtlMappingRt _rt = new SetOfflineTranDtlMappingRt() {
                        pCompNo = MasterCompNo,
                        pLst = _lst
                    };
                    int? _errCode = null;
                    string _errMsg = string.Empty;

                    __repository.SetOfflineTranDtlMapping(_rt, ref _errCode, ref _errMsg);

                    if (_errCode > 0) {
                        LogUtil.Log(LogType.Error, _errCode + " " + _errMsg);
                        throw new Exception(_errMsg);
                    }
                }
            } catch (Exception _ex) {
                LogUtil.Log(LogType.Error, _ex);
                IsFailedExecution = true;
                __retryUtil.SetCurrentStepFailed(_ex.ToString()); // Change status to failed
            }
        }

        private void SetTransferSMS(GetOfflineTranLstResult pOfflineTranData, long? pRollTranRIDInHQ = 0) {
            if (pRollTranRIDInHQ == 0) {
                return;
            }

            SMSProcess _sms = new SMSProcess();
            List<Share.Models.SMS.SetSMSModel> _rt = JsonConvert.DeserializeObject<List<Share.Models.SMS.SetSMSModel>>(pOfflineTranData.wParams);
            // SetTransferCentre SMS_CHIPI SMS bug fixed.
            _rt.Select(q => {
                q.RowID = (long)(pRollTranRIDInHQ ?? 0);
                q.pRowIDList = new List<long>() { pRollTranRIDInHQ ?? 0 };
                return q;
            }).ToList();
            var _smsResultList = _sms.SetTransferSMS(_rt);
        }

        /// <summary>
        /// Post a request to offline company to fetch its offline transaction
        /// </summary>
        private void SyncOfflineTran() {
            long? _RIDInHQForLaterUse = 0; // Get RowID From HQ, and then used for SMS or other detailed operation
            long? _lastOfflineTranDtlRID = 0; // When a detail record is the last element of an offline transaction, it will updated the offline transaction finished
            List<long> _stepIncluded = new List<long>();

            if (IsFailedExecution)
                return;

            //V2 database donot support openJSON
            LstOfflineTranLstResult.ForEach(q => {
                try {
                    if (IsFailedExecution)
                        return;

                    _lastOfflineTranDtlRID = LstOfflineTranLstResult.Where(x => x.RowID == q.RowID).OrderBy(x => x.wDtlRowID).Select(x => x.wDtlRowID).LastOrDefault(); // Assign the last element RID of offline transaction

                    q.wStartDateTime = DateTime.UtcNow.AddHours(8); //Start to sync

                    //Prevent unfinished task to be execued.
                    if (q.wIsCompletedTran == 'Y') {
                        //Start Syncing....
                        if (q.wDtlType.StartsWith(OFFLINE_TRAN_MAIN_TYPE.ROLLTRAN) || q.wDtlType.StartsWith(OFFLINE_TRAN_MAIN_TYPE.COUNTERBAL)) {
                            // Step 11, 12, Execute Rolling
                            ExecuteRolling(q, ref _RIDInHQForLaterUse);
                        } else if (q.wDtlType.StartsWith(OFFLINE_TRAN_MAIN_TYPE.PLACEIN)) {
                            // Step 11, 12, Execute Place
                            ExecutePlace(q, ref _RIDInHQForLaterUse);
                        } else if (q.wDtlType.StartsWith(OFFLINE_TRAN_MAIN_TYPE.COMPSHIFT)) {
                            // Step 11, 12, Execute Core
                            ExecuteCore(q);
                        } else if (q.wDtlType.StartsWith(OFFLINE_TRAN_MAIN_TYPE.CHIPTRAN)) {
                            // Step 11, 12, Execute ChipTran
                            ExecuteChipTran(q, ref _RIDInHQForLaterUse);
                        }
                        //End Syncing....

                        // Make task complete
                        if (!IsFailedExecution) {
                            q.wDtlStatus = 'C';

                            // Step 13, Update offline tran dtl complete
                            _stepIncluded.Clear();
                            _stepIncluded.AddRange(new List<long> { 13 });
                            __retryUtil.Run(13, _stepIncluded, () => {
                                SetOfflineTranDtl(new List<GetOfflineTranLstResult>() { q }, "U");
                            }, q.wDtlRowID);

                            q.NotifyDtlStatusChanged();

                            if (_lastOfflineTranDtlRID == q.wDtlRowID) {
                                q.wStatus = 'C';

                                // Step 14, Update Company offline tran in HQ when all dtl steps finished
                                _stepIncluded.Clear();
                                _stepIncluded.AddRange(new List<long> { 14 });
                                __retryUtil.Run(14, _stepIncluded, () => {
                                    SetOfflineTran(new List<GetOfflineTranLstResult>() { q }, "U");
                                }, q.wDtlRowID);

                                _RIDInHQForLaterUse = 0;
                            }
                        }
                    } else {
                        // Step 11, Incomplete task
                        _stepIncluded.Clear();
                        _stepIncluded.AddRange(new List<long> { 11 });
                        __retryUtil.Run(11, _stepIncluded, () => {
                            throw new Exception(String.Format(Lang.msgInCompleteOfflineTran, q.wDtlRowID));
                        }, q.wDtlRowID);
                    }
                } catch (Exception _ex) {
                    LogUtil.Log(LogType.Error, _ex);
                    IsFailedExecution = true;
                    Output = _ex.ToString();
                    __retryUtil.SetCurrentStepFailed(_ex.ToString()); // Change status to failed
                }
            });
        }

        public void DisposeTimer() {
            LogUtil.Log(LogType.Trace, "Stop Pinging");
            __timer.Dispose();
        }

        public void DisposeTimerDemo() {
            LogUtil.Log(LogType.Trace, "Stop Pinging");
        }

        public void RunTimer() {
            LogUtil.Log(LogType.Trace, "Start Comp " + wCompNo + " Pinging");
            __isFirstTimeFailed = (wIsOnline == 'Y');

            //Company load batch info
            if (!IsHQ && wIsOnline != 'Y') {
                OfflineTranBatchData = GetOfflineTranBatchLst();
            } else if (IsHQ) { // HQ load step log
                __retryUtil = new RetryUtil(__repository, wCompNo);
                __retryUtil.GetOfflineStepLogLst(); //Get the last failed log
                __wOnlineCopy = wIsOnline == '-' ? 'N' : wIsOnline; // Only in synchronization mode, status will be changed to '-', revert the status to the beginning of synchronization

                // Is there any failed statement
                if (__retryUtil.CurrentStep.wStatus == 'O') {
                    __retryUtil.CurrentStep.RecordState = "U";
                    __retryUtil.CurrentStep.wStatus = 'C';
                    __retryUtil.CurrentStep.wRemark = string.Empty;

                    __isRunning = true;
                    IsFailedExecution = true;
                }
            }

            //Start Timer
            AutoResetEvent _autoEvent = new AutoResetEvent(false);
            TimerCallback _timerDelegate = new TimerCallback(RunTimerTask);
            wTimer = new Timer(_timerDelegate, _autoEvent, 0, INTERVALSECOND);
        }

        public async Task RunTimerDemo() {
            LogUtil.Log(LogType.Trace, "Start Comp " + wCompNo + " Pinging");

            __isFirstTimeFailed = (wIsOnline == 'Y');
            //if (IsHQ) {
            if (wIsOnline == 'N') {
                await Task.Delay(6000);

                wIsOnline = '-';
                NotifyPropertyChanged("wIsOnline");
                List<GetOfflineTranBatchLstResult> _lstOfflineTranBatchLstResult = new List<GetOfflineTranBatchLstResult>();
                Dictionary<string, string> _dict = new Dictionary<string, string>();
                _dict.Add("row_id", "0");
                _lstOfflineTranBatchLstResult = PostOfflineDataFromComp<GetOfflineTranBatchLstResult>(GETOFFLINETRANBATCHLSTREQUEST, _dict);
                OfflineTranBatchData = _lstOfflineTranBatchLstResult.FirstOrDefault();
                OfflineTranBatchData.wStartSyncDateTime = DateTime.UtcNow.AddHours(8);

                //_dict.Clear();
                //_dict.Add("row_id", "0");
                //_dict.Add("batch_id", "0");
                //LstOfflineOALstResult = PostOfflineDataFromComp<GetOfflineOALstResult>(GETOfflineOALSTREQUEST, _dict);

                _dict.Clear();
                _dict.Add("row_id", "0");
                _dict.Add("comp_no", "0");
                LstOfflineTranLstResult = PostOfflineDataFromComp<GetOfflineTranLstResult>(GETOFFLINETRANLSTREQUEST, _dict);

                NotifyPropertyChanged("LstOfflineOALstResult");
                NotifyPropertyChanged("OfflineTranBatchData");
                NotifyPropertyChanged("wOfflineTranCnt");
                NotifyPropertyChanged("LstOfflineTranLstResult");

                await Task.Delay(2000);

                foreach (var item in LstOfflineTranLstResult) {
                    item.wDtlStatus = 'C';
                    item.wStartDateTime = DateTime.UtcNow.AddHours(8);
                    item.NotifyDtlStatusChanged();
                    await Task.Delay(2000);
                    item.wEndDateTime = DateTime.UtcNow.AddHours(8);
                }

                //System.Windows.MessageBoxResult result = System.Windows.MessageBox.Show("Sync Finished. Turn it Online ?", "", System.Windows.MessageBoxButton.YesNoCancel);

                //if (result == System.Windows.MessageBoxResult.Yes) {
                OfflineTranBatchData.wLastSyncDateTime = DateTime.UtcNow.AddHours(8);
                NotifyPropertyChanged("OfflineTranBatchData");
                Output = "\n>Finished";
                //wIsOnline = 'Y';
                //NotifyPropertyChanged("wIsOnline");
                //}
            }
        }
    }
}