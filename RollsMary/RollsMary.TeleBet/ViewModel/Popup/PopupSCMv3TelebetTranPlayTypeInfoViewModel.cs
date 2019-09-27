using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using RollsMary.TeleBet.Service;
using RollsMary.TeleBet.TelebetService;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.TeleBet.ViewModel.Popup {
    public class PopupSCMv3TelebetTranPlayTypeInfoViewModel : Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupSCMv3TelebetTranPlayTypeInfoViewModel>(TypeKey);
        }

        #region private properties
        private ITelebetRepository __repository;
        private long __adminssionID;
        #endregion private properties

        #region Constructor
        public PopupSCMv3TelebetTranPlayTypeInfoViewModel(ITelebetRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region getters and setters
        private ObservableCollection<GetTelebetTranPlayTypeInfoListResult> __TelebetTranPlayTypeInfoListResult;
        public ObservableCollection<GetTelebetTranPlayTypeInfoListResult> TelebetTranPlayTypeInfoListResult {
            get {
                if (__TelebetTranPlayTypeInfoListResult == null) {
                    __TelebetTranPlayTypeInfoListResult = new ObservableCollection<GetTelebetTranPlayTypeInfoListResult>();
                }
                return __TelebetTranPlayTypeInfoListResult;
            }
            set {
                Set(() => TelebetTranPlayTypeInfoListResult, ref __TelebetTranPlayTypeInfoListResult, value);
            }
        }

        private bool _IsEnableOperateRefNo = true;
        public bool IsEnableOperateRefNo {
            get { return _IsEnableOperateRefNo; }
            set { Set(() => IsEnableOperateRefNo, ref _IsEnableOperateRefNo, value); }
        }

        private bool _IsEnableBPlayRefNo = true;
        public bool IsEnableBPlayRefNo {
            get { return _IsEnableBPlayRefNo; }
            set { Set(() => IsEnableBPlayRefNo, ref _IsEnableBPlayRefNo, value); }
        }

        private string _OperateRefNo;
        public string OperateRefNo {
            get { return _OperateRefNo; }
            set { Set(() => OperateRefNo, ref _OperateRefNo, value); }
        }

        private string _BPlayRefNo;
        public string BPlayRefNo {
            get { return _BPlayRefNo; }
            set { Set(() => BPlayRefNo, ref _BPlayRefNo, value); }
        }
        #endregion

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPSCMV3TELEBETTRANPLAYTYPEINFO;
            ModuleTitle = Lang.typePOPUPSCMV3TELEBETTRANPLAYTYPEINFO_Core;

            TitleName = Lang.typePOPUPSCMV3TELEBETTRANPLAYTYPEINFO_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (TelebetTranPlayTypeInfoListResult.Count == 0 && string.IsNullOrEmpty(OperateRefNo) && string.IsNullOrEmpty(BPlayRefNo)) {
                ShowMessage(DialogType.Caution, Lang.txtMsgInfoPlsInputOperateRefNoOrBPlayRefNo);
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }
        #endregion

        #region private function
        private async void LoadData() {
            try {
                if (ParamIn != null) {
                    __adminssionID = ParamIn.bRowID;

                    IsBusy = true;
                    GetTelebetTranPlayTypeInfoListRp _rp = await __repository.GetTelebetTranPlayTypeInfoListAsync(new GetTelebetTranPlayTypeInfoListRt() {
                        pAdmissionID = __adminssionID
                    });

                    if (_rp.msg == "OK") {
                        TelebetTranPlayTypeInfoListResult = new ObservableCollection<GetTelebetTranPlayTypeInfoListResult>(_rp.wLst);
                        if (TelebetTranPlayTypeInfoListResult != null && TelebetTranPlayTypeInfoListResult.Count > 0) {
                            if (TelebetTranPlayTypeInfoListResult.Where(s => s.PlayType == "OPERATE").Any()) {
                                GetTelebetTranPlayTypeInfoListResult _tempOperateResult = TelebetTranPlayTypeInfoListResult.Where(s => s.PlayType == "OPERATE").FirstOrDefault();
                                if (_tempOperateResult != null) {
                                    OperateRefNo = _tempOperateResult.RefNo;
                                    if (_tempOperateResult.SysStatus == 'C') {
                                        IsEnableOperateRefNo = false;
                                    }
                                }
                            }

                            if (TelebetTranPlayTypeInfoListResult.Where(s => s.PlayType == "BPLAY").Any()) {
                                GetTelebetTranPlayTypeInfoListResult _tempOperateResult = TelebetTranPlayTypeInfoListResult.Where(s => s.PlayType == "BPLAY").FirstOrDefault();
                                if (_tempOperateResult != null) {
                                    BPlayRefNo = _tempOperateResult.RefNo;
                                    if (_tempOperateResult.SysStatus == 'C') {
                                        IsEnableBPlayRefNo = false;
                                    }
                                }
                            }
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
                    }
                }

            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
            }
        }

        private async void SaveData() {
            try {
                IsBusy = true;
                List<GetTelebetTranPlayTypeInfoListResult> _setListResult = new List<GetTelebetTranPlayTypeInfoListResult>();
                bool _isCallOperationMonitorTableApi = false;
                if (TelebetTranPlayTypeInfoListResult.Where(s => s.PlayType == "OPERATE").Any()) {
                    GetTelebetTranPlayTypeInfoListResult _tempOperateResult = TelebetTranPlayTypeInfoListResult.Where(s => s.PlayType == "OPERATE").FirstOrDefault();

                    _setListResult.Add(new GetTelebetTranPlayTypeInfoListResult() {
                        RowID = _tempOperateResult.RowID,
                        AdmissionID = _tempOperateResult.AdmissionID,
                        PlayType = "OPERATE",
                        RefNo = string.IsNullOrEmpty(OperateRefNo) ? "" : OperateRefNo,//如果一開始有記錄，清空的話，update為Empty
                        RecordState = "U",
                        SysStatus = 'O',
                        IsCallApiFundInBPlayInfo = "Y"
                    });
                } else if (!string.IsNullOrEmpty(OperateRefNo)) {
                    _setListResult.Add(new GetTelebetTranPlayTypeInfoListResult() {
                        RowID = 0,
                        AdmissionID = __adminssionID,
                        PlayType = "OPERATE",
                        RefNo = OperateRefNo,
                        RecordState = "I",
                        SysStatus = 'O',
                        IsCallApiFundInBPlayInfo = "Y"
                    });
                    _isCallOperationMonitorTableApi = true;
                }

                if (TelebetTranPlayTypeInfoListResult.Where(s => s.PlayType == "BPLAY").Any()) {
                    GetTelebetTranPlayTypeInfoListResult _tempBPlayResult = TelebetTranPlayTypeInfoListResult.Where(s => s.PlayType == "BPLAY").FirstOrDefault();

                    _setListResult.Add(new GetTelebetTranPlayTypeInfoListResult() {
                        RowID = _tempBPlayResult.RowID,
                        AdmissionID = _tempBPlayResult.AdmissionID,
                        PlayType = "BPLAY",
                        RefNo = BPlayRefNo,
                        RecordState = "U",
                        SysStatus = 'O',
                        IsCallApiFundInBPlayInfo = "Y"
                    });
                } else if (!string.IsNullOrEmpty(BPlayRefNo)) {
                    _setListResult.Add(new GetTelebetTranPlayTypeInfoListResult() {
                        RowID = 0,
                        AdmissionID = __adminssionID,
                        PlayType = "BPLAY",
                        RefNo = BPlayRefNo,//如果一開始有記錄，清空的話，update為Empty
                        RecordState = "I",
                        SysStatus = 'O',
                        IsCallApiFundInBPlayInfo = "Y"
                    });
                }

                SetProcessTelebetTranPlayTypeInfoRt _rt = new SetProcessTelebetTranPlayTypeInfoRt() {
                    pData = _setListResult.ToArray(),
                    pIsCallOperationMonitorTableApi = _isCallOperationMonitorTableApi
                };
                SetProcessTelebetTranPlayTypeInfoRp _rtn = await __repository.SetProcessTelebetTranPlayTypeInfoAsync(_rt);
                if (_rtn.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    base.Run_CloseCommand(PopupResultType.Success);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
                }
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _ex.InnerException);
            } finally {
                IsBusy = false;
            }

        }
        #endregion
    }
}
