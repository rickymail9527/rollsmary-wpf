using CRM.Booking.BookingService;
using CRM.Booking.Service;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Input;

namespace CRM.Booking.ViewModel.UserControls {

    public class UcRelatedCashTransferViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucOutAgentVM != null) {
                __ucOutAgentVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CashTransferDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private DateTime? __crtDt;
        private IBookingRepository __repository;
        private long? __bookingRid;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __outAgentCodeIn;
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        private bool __isAllChosenRefNoSelected;
        public bool IsAllChosenRefNoSelected {
            get { return __isAllChosenRefNoSelected; }
            set {
                Set(() => IsAllChosenRefNoSelected, ref __isAllChosenRefNoSelected, value);
                SelectedCashTransferByBookingData.Foreach(obj => obj.wIsSelected = value ? 'Y' : 'N');
            }
        }

        private bool __isAllSelected;
        public bool IsAllSelected {
            get { return __isAllSelected; }
            set {
                Set(() => IsAllSelected, ref __isAllSelected, value);
                CashTransferByBookingData.Foreach(obj => obj.wIsSelected = value ? 'Y' : 'N');
            }
        }

        private DataList<GetCashTransferByBookingResult> __cashTransferByBookingData;
        public DataList<GetCashTransferByBookingResult> CashTransferByBookingData {
            get { return __cashTransferByBookingData; }
            set { Set(() => CashTransferByBookingData, ref __cashTransferByBookingData, value); }
        }

        private DataList<GetCashTransferByBookingResult> __selectedCashTransferByBookingData;
        public DataList<GetCashTransferByBookingResult> SelectedCashTransferByBookingData {
            get { return __selectedCashTransferByBookingData; }
            set { Set(() => SelectedCashTransferByBookingData, ref __selectedCashTransferByBookingData, value); }
        }

        private DataList<GetCashTransferDtlLstResult> __cashTransferDtlData;
        public DataList<GetCashTransferDtlLstResult> CashTransferDtlData {
            get { return __cashTransferDtlData; }
            set { Set(() => CashTransferDtlData, ref __cashTransferDtlData, value); }
        }

        private ICommand __addCashTransferRefNoCommand;
        public ICommand AddCashTransferRefNoCommand {
            get {
                if (__addCashTransferRefNoCommand == null) {
                    __addCashTransferRefNoCommand = new RelayCommand<object>((param) => AddCashTransferRefNo());
                }
                return __addCashTransferRefNoCommand;
            }
        }

        private ICommand __removeSelectedCashTransferRefNoCommand;
        public ICommand RemoveSelectedCashTransferRefNoCommand {
            get {
                if (__removeSelectedCashTransferRefNoCommand == null) {
                    __removeSelectedCashTransferRefNoCommand = new RelayCommand<object>((param) => RemoveSelectedCashTransferRefNo());
                }
                return __removeSelectedCashTransferRefNoCommand;
            }
        }

        private ICommand __resetCashTransferRefNoCommand;
        public ICommand ResetCashTransferRefNoCommand {
            get {
                if (__resetCashTransferRefNoCommand == null) {
                    __resetCashTransferRefNoCommand = new RelayCommand<object>((param) => ResetCashTransferRefNo());
                }
                return __resetCashTransferRefNoCommand;
            }
        }

        private ICommand __resetSelectedCashTransferRefNoCommand;
        public ICommand ResetSelectedCashTransferRefNoCommand {
            get {
                if (__resetSelectedCashTransferRefNoCommand == null) {
                    __resetSelectedCashTransferRefNoCommand = new RelayCommand<object>((param) => ResetSelectedCashTransferRefNo());
                }
                return __resetSelectedCashTransferRefNoCommand;
            }
        }

        private UcAgentViewModel __ucOutAgentVM;
        public UcAgentViewModel UcOutAgentVM {
            get {
                if (__ucOutAgentVM == null) {
                    __ucOutAgentVM = new UcAgentViewModel(FunctionCd);
                    __ucOutAgentVM.wAgentCodeText = Lang.txtOutAgentCodeIn;
                    __ucOutAgentVM.wAgentCodeMinWidth = 160;
                    __ucOutAgentVM.IsShowAgentRemark = false;
                    __ucOutAgentVM.wIsEnabled = false;
                }

                return __ucOutAgentVM;
            }
        }
        #endregion PROPERTY

        #region CONSTRUCTOR
        public UcRelatedCashTransferViewModel() {
            __repository = new BookingRepository();
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        public override void Preload() {
            CashTransferDtlData = new DataList<GetCashTransferDtlLstResult>();
            CashTransferByBookingData = new DataList<GetCashTransferByBookingResult>();
            SelectedCashTransferByBookingData = new DataList<GetCashTransferByBookingResult>();

            __bookingRid = ParamIn.bRowID;
            if (ParamIn != null && ParamIn.bData != null) {
                GetCashTransferByBookingResult _bData = (ParamIn.bData as GetCashTransferByBookingResult);
                UcOutAgentVM.wAgentCodeIn = __outAgentCodeIn = _bData.wOutAgentCodeIn;
                __crtDt = _bData.wCrtDt;
            }

            LoadCashTransferDtl();
            LoadCashTransferByBooking();

            base.Preload();
        }

        public override void Run_SaveCommand() {
            SaveResult();
            base.Run_SaveCommand();
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCRELATEDCASHTRANSFER;
            ModuleTitle = "UCRELATEDCASHTRANSFER";
            TitleName = Lang.typeUCRELATEDCASHTRANSFER_Core;
            base.Set_ViewModel();
        }
        #endregion OVERRIDE FUNCTIONS

        #region ASYNC CALLS
        private async void LoadCashTransferByBooking() {
            try {
                GetCashTransferByBookingRt _rt = new GetCashTransferByBookingRt() {
                    pOutAgentCodeIn = __outAgentCodeIn,
                    pCrtDt = __crtDt,
                    bPageNum = 1,
                    bPageSize = int.MaxValue,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
                var _u = await Task.Factory.StartNew(() => __repository.GetCashTransferByBooking(_rt));

                if (_u.msg == "OK") {
                    if (_u.wLst?.Length > 0) {
                        CashTransferByBookingData = new DataList<GetCashTransferByBookingResult>(_u.wLst);

                        if (CashTransferDtlData != null && CashTransferDtlData.Count() > 0) {
                            var _lst = CashTransferDtlData.Where(obj => obj.wStatus == 'A').Select(obj => obj.wCashTransferRid).ToList();
                            CashTransferByBookingData.Where(obj => _lst.Contains(obj.RowID)).Foreach(obj => { SelectedCashTransferByBookingData.Add((GetCashTransferByBookingResult)RollsMary.Share.Utils.CloneObject(obj)); });
                            CashTransferByBookingData.Where(obj => _lst.Contains(obj.RowID)).Foreach(obj => obj.wIsSelected = 'Y');
                            ParamIn.bRefNo = GetUpdatedCashTransferRefNo();
                        }
                    } else {
                        if (CashTransferDtlData != null)
                            CashTransferDtlData.Clear();
                        if (CashTransferByBookingData != null)
                            CashTransferByBookingData.Clear();
                        if (SelectedCashTransferByBookingData != null)
                            SelectedCashTransferByBookingData.Clear();
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private async void LoadCashTransferDtl() {
            try {
                if (__bookingRid == 0)
                    return;

                GetCashTransferDtlLstRt _rt = new GetCashTransferDtlLstRt() {
                    pCashTransferRid = 0,
                    pBookingRid = __bookingRid,
                    bPageNum = 1,
                    bPageSize = int.MaxValue,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
                var _u = await Task.Factory.StartNew(() => __repository.GetCashTransferDtlLst(_rt));

                if (_u.msg == "OK") {
                    if (_u.wLst?.Length > 0) {
                        CashTransferDtlData = new DataList<GetCashTransferDtlLstResult>(_u.wLst);
                    } else {
                        if (CashTransferDtlData != null)
                            CashTransferDtlData.Clear();
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private async void SaveResult() {
            try {
                SetCashTransferDtlRt _rt = new SetCashTransferDtlRt();
                _rt.pLst = GetUpdatedCashTransferDtlResultData();
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;
                _rt.pCashTransferRid = 0; // parameter CashTransferRid should be empty
                _rt.bIp = LoginInfo.wCurrentIp;
                SetCashTransferDtlRp _rp = await Task.Factory.StartNew(() => __repository.SetCashTransferDtl(_rt));

                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "UC Related Cash Transfer", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    if (_rp.wLst?.Length > 0) {
                        CashTransferDtlData.Clear();
                        CashTransferByBookingData.Clear();
                        SelectedCashTransferByBookingData.Clear();

                        LoadCashTransferDtl();
                        LoadCashTransferByBooking();
                        ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "UC Related Cash Transfer", ParamIn.bActionType.ToString(), _ex.Message));
            }
        }
        #endregion ASYNC CALLS

        #region PRIVATE FUNCTIONS
        private void AddCashTransferRefNo() {
            try {
                foreach (GetCashTransferByBookingResult _item in CashTransferByBookingData.Where(obj => obj.wIsSelected == 'Y')) {
                    GetCashTransferByBookingResult _itemCopy = new GetCashTransferByBookingResult();
                    _itemCopy = (GetCashTransferByBookingResult)RollsMary.Share.Utils.CloneObject(_item);
                    _itemCopy.wIsSelected = 'N';
                    GetCashTransferDtlLstResult _dtlRecord = CashTransferDtlData.Where(obj => obj.wCashTransferRid == _item.RowID).FirstOrDefault();

                    if (_dtlRecord == null) {
                        IsDirty = true;
                        CashTransferDtlData.Add(new GetCashTransferDtlLstResult() {
                            RowID = 0,
                            wCashTransferRid = _item.RowID,
                            wBookingRid = (long)__bookingRid, // wrong
                            wStatus = 'A',
                            wCrtBy = base.UpdateUserRid ?? 0,
                            RecordState = "I"
                        });
                        SelectedCashTransferByBookingData.Add(_itemCopy);
                    } else if ((_dtlRecord.RecordState == "N" || _dtlRecord.RecordState == "U") && _dtlRecord.wStatus != 'A') {
                        IsDirty = true;
                        _dtlRecord.wStatus = 'A';
                        _dtlRecord.RecordState = "U";
                        SelectedCashTransferByBookingData.Add(_itemCopy);
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private SetCashTransferDtlResult[] GetUpdatedCashTransferDtlResultData() {
            List<SetCashTransferDtlResult> _cashTransferDtlData = new List<SetCashTransferDtlResult>();
            CashTransferDtlData.Foreach(obj => _cashTransferDtlData.Add(new SetCashTransferDtlResult() {
                RowID = obj.RowID,
                wCashTransferRid = obj.wCashTransferRid,
                wBookingRid = obj.wBookingRid,
                wStatus = obj.wStatus,
                wUpdBy = base.UpdateUserRid ?? 0,
                wUpdDt = DateTime.Now,
                RecordState = obj.RecordState
            }));
            return _cashTransferDtlData.ToArray();
        }

        private string GetUpdatedCashTransferRefNo() {
            string _aggRefNo = string.Empty;
            if (SelectedCashTransferByBookingData != null && SelectedCashTransferByBookingData.Count() > 0)
                _aggRefNo = string.Join(",", SelectedCashTransferByBookingData.Select(obj => obj.wRefNo));
            return _aggRefNo;
        }

        private void RemoveSelectedCashTransferRefNo() {
            try {
                DataList<GetCashTransferByBookingResult> _selectedCashTransferRefNoLstDataForLoop = new DataList<GetCashTransferByBookingResult>(SelectedCashTransferByBookingData);

                foreach (GetCashTransferByBookingResult _item in _selectedCashTransferRefNoLstDataForLoop.Where(obj => obj.wIsSelected == 'Y')) {
                    if (CashTransferDtlData.Any(obj => obj.wCashTransferRid == _item.RowID)) {
                        IsDirty = true;
                        GetCashTransferDtlLstResult _itemToRemove = CashTransferDtlData.Where(obj => obj.wCashTransferRid == _item.RowID).FirstOrDefault();

                        if (_itemToRemove != null) {
                            if (_itemToRemove.RecordState == "I") {
                                CashTransferDtlData.Remove(_itemToRemove);
                            } else {
                                CashTransferDtlData.Where(obj => obj.wCashTransferRid == _itemToRemove.RowID).Foreach(obj => {
                                    obj.wStatus = 'T';
                                    obj.RecordState = "U";
                                });
                                _itemToRemove.wStatus = 'T';
                                _itemToRemove.RecordState = "U";
                            }
                        }
                        SelectedCashTransferByBookingData.Remove(_item);
                        CashTransferByBookingData.Where(obj => obj.RowID == _item.RowID).Foreach(obj => obj.wIsSelected = 'N');
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void ResetCashTransferRefNo() {
            try {
                IsDirty = true;
                CashTransferByBookingData.Foreach(obj => obj.wIsSelected = 'N');
                DataList<GetCashTransferDtlLstResult> _remainingCashTransferRefNoLstData = new DataList<GetCashTransferDtlLstResult>(CashTransferDtlData.Where(obj => obj.RecordState == "N" || obj.RecordState == "U").ToList());
                _remainingCashTransferRefNoLstData.Foreach(obj => {
                    obj.wStatus = 'T';
                    obj.RecordState = "U";
                });
                CashTransferDtlData.Clear();
                CashTransferDtlData = new DataList<GetCashTransferDtlLstResult>(_remainingCashTransferRefNoLstData);
                SelectedCashTransferByBookingData.Clear();
                IsAllSelected = false;
                IsAllChosenRefNoSelected = false;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void ResetSelectedCashTransferRefNo() {
            try {
                SelectedCashTransferByBookingData.Foreach(obj => obj.wIsSelected = 'N');
                IsAllChosenRefNoSelected = false;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }
        #endregion PRIVATE FUNCTIONS
    }
}