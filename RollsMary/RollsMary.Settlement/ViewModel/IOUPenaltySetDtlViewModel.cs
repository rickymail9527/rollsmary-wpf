using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Linq;
using System.Threading;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Settlement.ViewModel {
    public class IOUPenaltySetDtlViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<IOUPenaltySetDtlViewModel>(TypeKey);
        }

        #region properties

        private ISettlementRepository __repository;
        private bool __isPageNew;
        private bool __isBulkUpdate;
        #endregion

        public IOUPenaltySetDtlViewModel(ISettlementRepository repository) {
            __repository = repository;
            ChkAgentSettingCommand = new RelayCommand<bool>(ChkAgentSetting);
        }


        #region getter and setter

        private UcCompanyViewModel _UcCompanyVM;
        public UcCompanyViewModel UcCompanyVM {
            get {
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new UcCompanyViewModel() {
                        IsShowAllCompany = false,
                        IsShowComp = false,
                        IsShowAllLocation = false,
                        IsShowCurrCode = true,
                        IsCurrCodeEnabled = true,
                        IsShowAllCurrency = true
                    };
                }
                return _UcCompanyVM;
            }
        }
        //股東組
        private UcAgentViewModel _UcShareGrpVM;
        public UcAgentViewModel UcShareGrpVM {
            get {
                if (_UcShareGrpVM == null) {
                    _UcShareGrpVM = new UcAgentViewModel(this.FunctionCd);
                    _UcShareGrpVM.wAgentCodeText = Lang.wIsShareGrp;
                    _UcShareGrpVM.PropertyChanged += _UcShareGrpVM_PropertyChanged;
                }
                return _UcShareGrpVM;
            }
        }

        //股東
        private UcAgentViewModel _UcShareVM;
        public UcAgentViewModel UcShareVM {
            get {
                if (_UcShareVM == null) {
                    _UcShareVM = new UcAgentViewModel(this.FunctionCd);
                    _UcShareVM.wAgentCodeText = Lang.global_txtAgentTypeShare;
                    //_UcShareVM.PropertyChanged += _UcShareVM_PropertyChanged;
                }
                return _UcShareVM;
            }
        }
        //個人戶口
        private UcAgentViewModel _UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (_UcAgentVM == null) {
                    _UcAgentVM = new UcAgentViewModel(this.FunctionCd);
                    _UcAgentVM.wAgentCodeText = Lang.txtIndividualAgent;
                    //_UcAgentVM.PropertyChanged += _UcAgentVM_PropertyChanged;
                }
                return _UcAgentVM;
            }
        }

        private GetIOUPenaltySetListResult _IOUPenalty;
        public GetIOUPenaltySetListResult IOUPenalty { get { return _IOUPenalty; } set { Set(() => IOUPenalty, ref _IOUPenalty, value); } }
        private List<GetIOUPenaltySetListResult> _IOUPenaltyLst;
        private List<GetIOUPenaltySetListResult> IOUPenaltyLst { get { return _IOUPenaltyLst; } set { Set(() => IOUPenaltyLst, ref _IOUPenaltyLst, value); } }
        //日期的可見性
        private Visibility _VisSpCurDateTime;
        public Visibility VisSpCurDateTime { get { return _VisSpCurDateTime; } set { Set(() => VisSpCurDateTime, ref _VisSpCurDateTime, value); } }
        //個人股東可見性
        private Visibility _VisAgentVM;
        public Visibility VisAgentVM { get { return _VisAgentVM; } set { Set(() => VisAgentVM, ref _VisAgentVM, value); } }
        //股東可見性
        private Visibility _VisSpShare;
        public Visibility VisSpShare { get { return _VisSpShare; } set { Set(() => VisSpShare, ref _VisSpShare, value); } }
        //tbDownIndvCreditDay文本的控制
        private string _wCreditDayTitle = Lang.txtDownLineCreditDay;
        public string wCreditDayTitle { get { return _wCreditDayTitle; } set { Set(() => wCreditDayTitle, ref _wCreditDayTitle, value); } }
        //tbDownIndvPenaltyRate文本的控制
        private string _wPenaltyRateTitle = Lang.txtDownLinePenaltyRate;
        public string wPenaltyRateTitle { get { return _wPenaltyRateTitle; } set { Set(() => wPenaltyRateTitle, ref _wPenaltyRateTitle, value); } }

        private string __wRollSource = "";
        public string wRollSource { get { return __wRollSource; } set { Set(() => wRollSource, ref __wRollSource, value); } }
        //CheckBox的可用性
        private bool _IsChkEnable = true;
        public bool IsChkEnable { get { return _IsChkEnable; } set { Set(() => IsChkEnable, ref _IsChkEnable, value); } }

        private bool _IsIsNew = true;
        public bool IsNew { get { return _IsIsNew; } set { Set(() => IsNew, ref _IsIsNew, value); } }

        private bool _wIsChecked;
        public bool wIsChecked { get { return _wIsChecked; } set { Set(() => wIsChecked, ref _wIsChecked, value); } }

        private List<Option> _RollSourceLst = Share.Global.OptionLst.RollSource.Options_RollSource_IOUPenalty_All;
        public List<Option> RollSourceLst {
            get { return _RollSourceLst; }
            set {

                Set(() => RollSourceLst, ref _RollSourceLst, value);
            }
        }
        #endregion

        #region ICommand
        public ICommand ChkAgentSettingCommand { get; set; }
        #endregion

        #region public functions

        public override void Preload() {
            if (ParamIn != null) {
                InitPageAndLoadData();
            }
            base.Preload();
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.IOUPENALTYSETDTL;
            this.TitleName = Lang.typeIOUPENALTYSETDTL_Core;
            base.Set_ViewModel();
        }


        ////public override bool Before_DelCommand() {
        ////    if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
        ////        return true;
        ////    }
        ////    return false;
        ////}

        public override bool Before_SaveCommand() {
            bool _isAllRequireFieldHasValue = true;

            //Check All Field has value start
            //地點，公司，貨幣
            if (_isAllRequireFieldHasValue) {
                if ((string.IsNullOrEmpty(UcCompanyVM.wLocation)) || UcCompanyVM.wCompNo == 0 || UcCompanyVM.wCurrCode == null) {
                    _isAllRequireFieldHasValue = false;
                }
            }
            //股東組，股東，戶口
            if (_isAllRequireFieldHasValue) {
                if ((UcShareGrpVM.wAgentCodeIn == null && true) ||
                    (wIsChecked == false && UcShareVM.wAgentCodeIn == null && SysInfo.mSysTable.Where(w => w.wItemCode == "IOU_PENALTY_MUST_INPUT_AGENT").Select(g => g.wValue).FirstOrDefault() == "Y") ||
                    (wIsChecked == true && UcAgentVM.wAgentCodeIn == null)
                    ) {
                    _isAllRequireFieldHasValue = false;
                }

            }
            //借貸來源，股東天數/息率，下線天數/息率
            if (_isAllRequireFieldHasValue) {
                if (!RollSourceLst.Any(r => r.IsSelected) ||
                    (wIsChecked == false && (IOUPenalty.wPenaltyRate_Share == null || IOUPenalty.wCreditDay_Share == null)) ||
                    IOUPenalty.wPenaltyRate == null || IOUPenalty.wCreditDay == null) {
                    _isAllRequireFieldHasValue = false;
                }
            }

            if (!_isAllRequireFieldHasValue) {
                ShowMessage(DialogType.Information, Lang.txtMsgInfoInputMissing);
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_DelCommand() {
            DeleteData();
            base.Run_DelCommand();
        }
        public override void Run_SaveCommand() {
            if (__isBulkUpdate) {
                BulkSaveData();
            } else {
                SaveData();
            }

            base.Run_SaveCommand();
        }

        #endregion

        #region private functions

        private void InitPageAndLoadData() {
            //通過判斷ActionType來決定頁面           
            __isPageNew = (ParamIn.bActionType == ActionType.INSERT);
            if (ParamIn.bData != null) {
                __isBulkUpdate = (ParamIn.bData.GetType() == typeof(List<GetIOUPenaltySetListResult>));
            }
            if (ParamIn.bActionType == ActionType.INSERT || __isBulkUpdate)
                Set_CommandEnable(CommandLst.DelCommand, false);
            //設置標題
            // this.TitleName = (__isPageNew ? Lang.global_btnAddNew : Lang.global_btnEdit) + Lang.txtPenalty;
            SetDtlTitleName(Lang.txtPenalty);
            InitControl();
            LoadData();
        }

        //RecCheck
        private void InitControl() {
            if (__isPageNew) {
                VisSpCurDateTime = Visibility.Collapsed;
            } else {
                UcCompanyVM.wIsEnabled = false;
                VisSpCurDateTime = Visibility.Visible;
                UcShareGrpVM.wIsEnabled = false;
                UcShareVM.wIsEnabled = false;
                UcAgentVM.wIsEnabled = false;
                IsChkEnable = false;
                IsNew = false;
            }
        }

        private void LoadData() {
            string _curShareGrpCodeIn = "";
            string _curShareCodeIn = "";
            string _curAgentCodeIn = "";
            foreach (var i in RollSourceLst)
                i.IsSelected = false;
            //說明是新加
            if (__isPageNew) {
                IOUPenalty = new GetIOUPenaltySetListResult() {
                    wCompLocation = LoginInfo.wCompLocation,
                    wCompLocationGrp = LoginInfo.wCompLocationGrp,
                    wCompNo = LoginInfo.wCompNo,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wCurDateTime = DateTime.UtcNow.AddHours(8),
                    wAgentCodeIn_Group = "",
                    wAgentCodeIn_Share = "",
                    wAgentCodeIn = "",
                    wCreditDay_Share = 0,
                    wPenaltyRate_Share = 0,
                    wCreditDay = 0,
                    wPenaltyRate = 0,
                    wRemark = "",
                    wStatus = 'O',
                    wType = 'D',
                };
                // For Bulk Update
            } else if (__isBulkUpdate) {
                IOUPenaltyLst = (List<GetIOUPenaltySetListResult>)ParamIn.bData;
                IOUPenalty = IOUPenaltyLst.FirstOrDefault();
                UcAgentVM.IsShowAgentRemark = false;
                foreach (var i in IOUPenaltyLst) {
                    RollSourceLst.Where(r => r.Key == i.wRollSource).FirstOrDefault().IsSelected = true;
                }
            } else {
                IOUPenalty = (GetIOUPenaltySetListResult)ParamIn.bData;
                //UcAgentVM.IsReadOnly = true;
                UcAgentVM.IsShowAgentRemark = false;
            }
            _curShareGrpCodeIn = IOUPenalty.wAgentCodeIn_Group ?? "";
            _curShareCodeIn = IOUPenalty.wAgentCodeIn_Share ?? "";
            _curAgentCodeIn = IOUPenalty.wAgentCodeIn ?? "";
            if (!string.IsNullOrEmpty(_curShareGrpCodeIn)) UcShareGrpVM.wAgentCodeIn = _curShareGrpCodeIn;
            if (!string.IsNullOrEmpty(_curShareCodeIn)) UcShareVM.wAgentCodeIn = _curShareCodeIn;
            if (!string.IsNullOrEmpty(_curAgentCodeIn)) UcAgentVM.wAgentCodeIn = _curAgentCodeIn;
            wIsChecked = IOUPenalty.wType == 'D' ? false : true;
            ChkAgentSetting(wIsChecked);
            UcCompanyVM.wCompNo = IOUPenalty.wCompNo;
            if (!string.IsNullOrEmpty(IOUPenalty.wCompLocation)) UcCompanyVM.wLocation = IOUPenalty.wCompLocation;
            UcCompanyVM.wCurrCode = IOUPenalty.wCurrCode;
            //wRollSource = IOUPenalty.wRollSource;
            if (!string.IsNullOrEmpty(IOUPenalty.wRollSource)) {
                foreach (var i in RollSourceLst) {
                    if (i.Key == IOUPenalty.wRollSource)
                        i.IsSelected = true;
                }
            }
        }

        //chkIndividualAgentSetting_Click
        private void ChkAgentSetting(bool flag) {
            VisSpShare = Visibility.Visible;
            VisAgentVM = Visibility.Collapsed;
            wCreditDayTitle = Lang.txtDownLineCreditDay;
            wPenaltyRateTitle = Lang.txtDownLinePenaltyRate;
            if (flag) {
                VisSpShare = Visibility.Collapsed;
                VisAgentVM = Visibility.Visible;
                wCreditDayTitle = Lang.txtIndividualCreditDay;
                wPenaltyRateTitle = Lang.txtIndividualPenaltyRate;
            }
        }
        private async void DeleteData() {
            char __pActionType = 'D';
            List<GetIOUPenaltySetListResult> dataLst = new List<GetIOUPenaltySetListResult>();
            dataLst.Add(IOUPenalty);
            SetIOUPenalyteSetRt _rt = new SetIOUPenalyteSetRt() { pDataLst = dataLst.ToArray(), bActionType = __pActionType, bMainCompNo = LoginInfo.wCompNo };
            string _u = await __repository.SetIOUPenalyteSet(_rt);
            if (_u == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _u);
            }

        }

        private async void SaveData() {
            GetIOUPenaltySetListResult _data = IOUPenalty;
            _data.wUpdBy = base.UpdateUserRid ?? 0;
            _data.wUpdDt = DateTime.UtcNow.AddHours(8);
            if (__isPageNew) {
                //_data.wCompNo = (cbCompCage.SelectedItem as spqGetCompCageListResult).wCompNo;
                _data.wCompNo = UcCompanyVM.wCompNo;
                //_data.wCageCodeIn = (cbCompCage.SelectedItem as spqGetCompCageListResult).wCageCodeIn;
                _data.wCageCodeIn = UcCompanyVM.wCageCodeIn;
                _data.wAgentCodeIn_Group = UcShareGrpVM.wAgentCodeIn;
                if (wIsChecked == false) {
                    _data.wAgentCodeIn_Share = (UcShareVM.wAgentCodeIn == null) ? "" : UcShareVM.wAgentCodeIn;
                    _data.wAgentCodeIn = "";
                    _data.wType = 'D';
                } else {
                    _data.wAgentCodeIn_Share = "";
                    _data.wAgentCodeIn = (UcAgentVM.wAgentCodeIn == null) ? "" : UcAgentVM.wAgentCodeIn;
                    _data.wCreditDay_Share = 0;
                    _data.wPenaltyRate_Share = 0;
                    _data.wType = 'I';
                }
                _data.wStatus = 'O';
                _data.wCurrCode = UcCompanyVM.wCurrCode;
                //_data.wRollSource = wRollSource;
            }
            List<GetIOUPenaltySetListResult> dataLst = new List<GetIOUPenaltySetListResult>();
            if (UcCompanyVM.wCurrCode == "" || wRollSource == "") {
                GetIOUPenaltySetListResult _tmpData = new GetIOUPenaltySetListResult();
                foreach (Option currCodeOpt in UcCompanyVM.CurrCodeResult) {
                    if ((UcCompanyVM.wCurrCode != currCodeOpt.Key && UcCompanyVM.wCurrCode != "") || currCodeOpt.Key == "")
                        continue;
                    _data.wCurrCode = currCodeOpt.Key;
                    foreach (Option rollSourceOpt in RollSourceLst) {
                        if ((!rollSourceOpt.IsSelected && !RollSourceLst.Where(r => r.Key == "").FirstOrDefault().IsSelected) || rollSourceOpt.Key == "")
                            continue;
                        _tmpData = new GetIOUPenaltySetListResult();
                        _tmpData.RowID = _data.RowID;
                        _tmpData.wAgentCName = _data.wAgentCName;
                        _tmpData.wAgentCode = _data.wAgentCode;
                        _tmpData.wAgentCodeIn = _data.wAgentCodeIn;
                        _tmpData.wAgentCodeIn_Group = _data.wAgentCodeIn_Group;
                        _tmpData.wAgentCodeIn_Share = _data.wAgentCodeIn_Share;
                        _tmpData.wAgentCode_Display = _data.wAgentCode_Display;
                        _tmpData.wAgentEName = _data.wAgentEName;
                        _tmpData.wCageCodeIn = _data.wCageCodeIn;
                        _tmpData.wCnt = _data.wCnt;
                        _tmpData.wCompLocation = _data.wCompLocation;
                        _tmpData.wCompLocationGrp = _data.wCompLocationGrp;
                        _tmpData.wCompNo = _data.wCompNo;
                        _tmpData.wCreditDay = _data.wCreditDay;
                        _tmpData.wCreditDay_Share = _data.wCreditDay_Share;
                        _tmpData.wCurDateTime = _data.wCurDateTime;
                        _tmpData.wCurrCode = _data.wCurrCode;
                        _tmpData.wLineGrp = _data.wLineGrp;
                        _tmpData.wPenaltyRate = _data.wPenaltyRate;
                        _tmpData.wPenaltyRate_Share = _data.wPenaltyRate_Share;
                        _tmpData.wRemark = _data.wRemark;
                        //_tmpData.wRollSource = _data.wRollSource;
                        _tmpData.wShare = _data.wShare;
                        _tmpData.wShareCName = _data.wShareCName;
                        _tmpData.wShareEName = _data.wShareEName;
                        _tmpData.wShareGroup = _data.wShareGroup;
                        _tmpData.wShareGroup_Old = _data.wShareGroup_Old;
                        _tmpData.wStatus = _data.wStatus;
                        _tmpData.wType = _data.wType;
                        _tmpData.wUpdBy = _data.wUpdBy;
                        _tmpData.wUpdDt = _data.wUpdDt;
                        _tmpData.wUserCName = _data.wUserCName;

                        _tmpData.wRollSource = rollSourceOpt.Key;
                        dataLst.Add(_tmpData);
                    }
                }
            } else {
                dataLst.Add(_data);
            }

            char __pActionType = __isPageNew ? 'I' : 'U';
            SetIOUPenalyteSetRt _rt = new SetIOUPenalyteSetRt() { pDataLst = dataLst.ToArray(), bActionType = __pActionType, bMainCompNo = LoginInfo.wCompNo };
            string _u = await __repository.SetIOUPenalyteSet(_rt);
            if (_u == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _u);
            }

        }

        private async void BulkSaveData() {
            List<GetIOUPenaltySetListResult> dataLst = new List<GetIOUPenaltySetListResult>();

            foreach (var i in IOUPenaltyLst) {
                GetIOUPenaltySetListResult _data = i;
                _data.wUpdBy = base.UpdateUserRid ?? 0;
                _data.wUpdDt = DateTime.UtcNow.AddHours(8);
                _data.wCreditDay = IOUPenalty.wCreditDay;
                _data.wCreditDay_Share = IOUPenalty.wCreditDay_Share;
                _data.wPenaltyRate = IOUPenalty.wPenaltyRate;
                _data.wPenaltyRate_Share = IOUPenalty.wPenaltyRate_Share;
                _data.wRemark = IOUPenalty.wRemark;

                dataLst.Add(_data);
            }

            char __pActionType = 'U';
            SetIOUPenalyteSetRt _rt = new SetIOUPenalyteSetRt() { pDataLst = dataLst.ToArray(), bActionType = __pActionType, bMainCompNo = LoginInfo.wCompNo };
            string _u = await __repository.SetIOUPenalyteSet(_rt);
            if (_u == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _u);
            }
        }

        private void _UcShareGrpVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            if (e.PropertyName == "wAgentCodeIn") {
                if (!string.IsNullOrEmpty(UcShareGrpVM.wAgentCodeIn) && UcShareGrpVM.AgentData != null) {
                    if (SysInfo.mSysTable.Where(w => w.wItemCode == "IOU_PENALTY_ALLOWLINE").Select(g => g.wValue).FirstOrDefault() == "N") {
                        if (UcShareGrpVM.AgentData.wAgentLevel != 2) {
                            UcShareGrpVM.IsShowAgentRemark = false;
                            UcShareGrpVM.wAgentCodeIn = null;
                            UcShareGrpVM.wAgentCode = null;
                            Application.Current.Dispatcher.BeginInvoke(System.Windows.Threading.DispatcherPriority.ApplicationIdle, (ThreadStart)delegate () { ShowMessage(DialogType.Error, Lang.global_msgInvalidInputData); });
                        } else {
                            UcShareGrpVM.IsShowAgentRemark = true;
                        }
                    } else if (UcShareGrpVM.AgentData.wAgentLevel > 2) {
                        UcShareGrpVM.IsShowAgentRemark = false;
                        UcShareGrpVM.wAgentCodeIn = null;
                        UcShareGrpVM.wAgentCode = null;
                        Application.Current.Dispatcher.BeginInvoke(System.Windows.Threading.DispatcherPriority.ApplicationIdle, (ThreadStart)delegate () { ShowMessage(DialogType.Error, Lang.global_msgInvalidInputData); });
                    } else {
                        UcShareGrpVM.IsShowAgentRemark = true;
                    }

                }
            }
        }

        private void _UcShareVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            if (e.PropertyName == "wAgentCodeIn") {
                if (!string.IsNullOrEmpty(UcShareVM.wAgentCodeIn) && UcShareVM.AgentData != null) {
                    if (UcShareVM.AgentData.wAgentLevel != 3) {
                        UcShareVM.IsShowAgentRemark = false;
                        UcShareVM.wAgentCodeIn = null;
                        UcShareVM.wAgentCode = null;
                        Application.Current.Dispatcher.BeginInvoke(System.Windows.Threading.DispatcherPriority.ApplicationIdle, (ThreadStart)delegate () { ShowMessage(DialogType.Error, Lang.global_msgInvalidInputData); });
                    } else {
                        UcShareVM.IsShowAgentRemark = true;
                    }
                }
            }
        }

        private void _UcAgentVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            if (e.PropertyName == "wAgentCodeIn") {
                if (!string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn) && UcAgentVM.AgentData != null) {
                    if (UcAgentVM.AgentData.wAgentLevel < 4) {
                        UcAgentVM.IsShowAgentRemark = false;
                        UcAgentVM.wAgentCodeIn = null;
                        UcShareVM.wAgentCode = null;
                        Application.Current.Dispatcher.BeginInvoke(System.Windows.Threading.DispatcherPriority.ApplicationIdle, (ThreadStart)delegate () { ShowMessage(DialogType.Error, Lang.global_msgInvalidInputData); });
                    } else {
                        UcAgentVM.IsShowAgentRemark = true;
                    }
                }
            }
        }
        #endregion
    }
}
