using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.View.UserControls;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Settlement.Model;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Settlement.View;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.OptionItem;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;


namespace RollsMary.Settlement.ViewModel {
    public class SettleTranLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
            }
            if (_spvm != null)
                _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SettleTranLstViewModel>(TypeKey);
        }

        #region private properties
        private ISettlementRepository _repository;
        private List<GetSettleTranDtlSumResult> __dataDtlSumLst;
        private GetSettleTranResult __workingRecord;
        private bool __isCentralLogin = false;
        private DateTime __LastMthEndPeriod = DateTime.MinValue;
        private decimal __IOUExpireAmount;
        private decimal __Commission;
        private string __printType = "";
        //private ActionType __Action = ActionType.NONE;

        private long __UpdateUserRid;
        private string __remark;
        private string __cancelRemark;
        private string __recByCName;
        private string __updByActionCode;

        private long? __authByUserRID;
        private long? __centralUpdByUserRID;
        private long? __skipIVRAuthByUserRID;
        private long __customerRid = 0;
        private DateTime __centralUpdDt = DateTime.MinValue;
        #endregion

        #region Constructor
        //public SettleTranLstViewModel() {
        //    //if (GalaSoft.MvvmLight.ViewModelBase.IsInDesignModeStatic) {
        //    //    AllCommission_Local = "123,321.00";
        //    //    SettledCommission_Local = "123,321.00";
        //    //    OutstandingCommission_Local = "123,321.00";

        //    //    AllCommission_Macau = "123,321.00";
        //    //    SettledCommission_Macau = "123,321.00";
        //    //    OutstandingCommission_Macau = "123,321.00";
        //    //}
        //}
        public SettleTranLstViewModel(ISettlementRepository repository) {
            _repository = repository;

        }
        #endregion

        #region getters and setters
        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);

                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    //戶口， 狀態，顯示，地區，戶口，中文姓名，日期，出糧地點，顯示預視資料
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 1, pText_Text = Lang.wYearMth, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.SettleTranStatusOptLst.OptionsAll, pUcList_ItemListName = Lang.wStatus });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList2, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.SettleTranShowOptLst.OptionsAll, pUcList_ItemListName = Lang.txtDisplay });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pCompIsShowAllLocation = false });
                    _spvm.UcCompanyVM.wLocationText = Lang.txtArea;
                    _spvm.UcCompanyVM.IsShowLocationCurrCodeOnly = true;
                    _spvm.UcCompanyVM.IsShowAllLocation = false;
                    _spvm.UcCompanyVM.IsShowComp = false;
                    _spvm.UcCompanyVM.VisComp = Visibility.Collapsed;
                    _spvm.UcCompanyVM.IsCurrCodeEnabled = false;
                    _spvm.UcCompanyVM.wLocation = LoginInfo.wLocation;
                    _spvm.UcCompanyVM.wCompNo = LoginInfo.wCompNo;

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text2, pSeq = 6, pText_Text = Lang.global_txtCName, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.DateTimePeriod, pSeq = 7, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });


                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company2, pSeq = 8, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pIsCompanyAll = true });
                    _spvm.UcCompanyVM2.wCompanyText = Lang.wPaidCompCName;
                    _spvm.UcCompanyVM2.IsShowAllLocation = _spvm.UcCompanyVM2.IsShowComp = _spvm.UcCompanyVM2.IsShowCurrCode = _spvm.UcCompanyVM2.IsShowLocation = false;
                    _spvm.UcCompanyVM2.IsShowDropDownComp = true;
                    //_spvm.UcCompanyVM2.wCompNo = 0;
                    //_spvm.UcCompanyVM2.IsCompanyAll = true;

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.CheckBox1, pSeq = 9, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pCheckBox_Content = Lang.txtDisplayTryRun });

                    _spvm.UcAgentCodeVM.wAgentCodeText = Lang.global_txtAgent;
                    _spvm.UcDateTimePeriodVM.Reset();
                    _spvm.PropertyChanged += _spvm_PropertyChanged;
                    //SetInitSearchPanel();
                }
                return _spvm;
            }
        }



        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        private ObservableCollection<GetSettleLocationPeriodResult> __PeriodLst;
        public ObservableCollection<GetSettleLocationPeriodResult> PeriodLst { get { return __PeriodLst; } set { Set(() => PeriodLst, ref __PeriodLst, value); } }

        private ObservableCollection<GetSettleTranResult> __SettleTranLst;
        public ObservableCollection<GetSettleTranResult> SettleTranLst { get { return __SettleTranLst; } set { Set(() => SettleTranLst, ref __SettleTranLst, value); } }

        private ObservableCollection<GetSettleTranDtlSumResult> __SettleTranDtlSumLst;
        public ObservableCollection<GetSettleTranDtlSumResult> SettleTranDtlSumLst { get { return __SettleTranDtlSumLst; } set { Set(() => SettleTranDtlSumLst, ref __SettleTranDtlSumLst, value); } }

        private ObservableCollection<GetCommissionSummaryResult> __CommissionSummaryLst;
        public ObservableCollection<GetCommissionSummaryResult> CommissionSummaryLst { get { return __CommissionSummaryLst; } set { Set(() => CommissionSummaryLst, ref __CommissionSummaryLst, value); } }

        //public bool IsCentralLogin { get { return __isCentralLogin;} set {Set(() => IsCentralLogin, ref __isCentralLogin, value);} }
        private string __AllCommission_Local = "";
        public string AllCommission_Local { get { return __AllCommission_Local; } set { Set(() => AllCommission_Local, ref __AllCommission_Local, value); } }

        private string __SettledCommission_Local = "";
        public string SettledCommission_Local { get { return __SettledCommission_Local; } set { Set(() => SettledCommission_Local, ref __SettledCommission_Local, value); } }

        private string __OutstandingCommission_Local = "";
        public string OutstandingCommission_Local { get { return __OutstandingCommission_Local; } set { Set(() => OutstandingCommission_Local, ref __OutstandingCommission_Local, value); } }

        private string __AllCommission_Macau = "";
        public string AllCommission_Macau { get { return __AllCommission_Macau; } set { Set(() => AllCommission_Macau, ref __AllCommission_Macau, value); } }

        private string __SettledCommission_Macau = "";
        public string SettledCommission_Macau { get { return __SettledCommission_Macau; } set { Set(() => SettledCommission_Macau, ref __SettledCommission_Macau, value); } }

        private string __OutstandingCommission_Macau = "";
        public string OutstandingCommission_Macau { get { return __OutstandingCommission_Macau; } set { Set(() => OutstandingCommission_Macau, ref __OutstandingCommission_Macau, value); } }

        private bool __IsPeriodBusy;
        public bool IsPeriodBusy { get { return __IsPeriodBusy; } set { Set(() => IsPeriodBusy, ref __IsPeriodBusy, value); } }

        //private string __IsCentralUpdByVisable = "N";
        //public string IsCentralUpdByVisable { get { return __IsCentralUpdByVisable; } set { __IsCentralUpdByVisable = value; RaisePropertyChanged("IsCentralUpdByVisable"); } }

        //private string __IsCentralAuthVisable = "N";
        //public string IsCentralAuthVisable { get { return __IsCentralAuthVisable; } set { __IsCentralAuthVisable = value; RaisePropertyChanged("IsCentralAuthVisable"); } }

        private string __HideColumns = "";

        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        //chkMthEndRptUseOldFormat
        private bool __IsMthEndRptUseOldFormat = false;
        public bool IsMthEndRptUseOldFormat { get { return __IsMthEndRptUseOldFormat; } set { Set(() => IsMthEndRptUseOldFormat, ref __IsMthEndRptUseOldFormat, value); } }

        //chkIsIncludeSummaryDownDtl
        private bool __IsIncludeSummaryDownDtl = true;
        public bool IsIncludeSummaryDownDtl { get { return __IsIncludeSummaryDownDtl; } set { Set(() => IsIncludeSummaryDownDtl, ref __IsIncludeSummaryDownDtl, value); } }

        //chkIsIncludeFoodDrinkBF
        private bool __IsIncludeFoodDrinkBF = true;
        public bool IsIncludeFoodDrinkBF { get { return __IsIncludeFoodDrinkBF; } set { Set(() => IsIncludeFoodDrinkBF, ref __IsIncludeFoodDrinkBF, value); } }

        //chkIsIncludeMarkerRpt
        private bool __IsIncludeMarkerRpt = true;
        public bool IsIncludeMarkerRpt { get { return __IsIncludeMarkerRpt; } set { Set(() => IsIncludeMarkerRpt, ref __IsIncludeMarkerRpt, value); } }

        //chkIsIncludeExpenseBF
        private bool __IsIncludeExpenseBF = true;
        public bool IsIncludeExpenseBF { get { return __IsIncludeExpenseBF; } set { Set(() => IsIncludeExpenseBF, ref __IsIncludeExpenseBF, value); } }

        //chkIsIncludeMthEndExpense
        private bool __IsIncludeMthEndExpense = true;
        public bool IsIncludeMthEndExpense { get { return __IsIncludeMthEndExpense; } set { Set(() => IsIncludeMthEndExpense, ref __IsIncludeMthEndExpense, value); } }
        #endregion

        #region ICommand
        private ICommand __EditPeriodCommand;
        public ICommand EditPeriodCommand {
            get {
                if (__EditPeriodCommand == null) {
                    __EditPeriodCommand = new RelayCommand(() => EditPeriod());
                }
                return __EditPeriodCommand;
            }
        }
        private ICommand __ManageCommand;
        public ICommand ManageCommand {
            get {
                if (__ManageCommand == null) {
                    __ManageCommand = new RelayCommand(() => Manage());
                }
                return __ManageCommand;
            }
        }

        private ICommand __PrintCommand;
        public ICommand PrintCommand {
            get {
                if (__PrintCommand == null) {
                    __PrintCommand = new RelayCommand<GetSettleTranResult>((obj) => Print(obj));
                }
                return __PrintCommand;
            }
        }

        private ICommand __ReprintCommand;
        public ICommand ReprintCommand {
            get {
                if (__ReprintCommand == null) {
                    __ReprintCommand = new RelayCommand<GetSettleTranResult>((obj) => Reprint(obj));
                }
                return __ReprintCommand;
            }
        }

        private ICommand __PreviewCommand;
        public ICommand PreviewCommand {
            get {
                if (__PreviewCommand == null) {
                    __PreviewCommand = new RelayCommand<GetSettleTranResult>((obj) => Preview(obj));
                }
                return __PreviewCommand;
            }
        }

        private ICommand __CancelCommand;
        public ICommand CancelCommand {
            get {
                if (__CancelCommand == null) {
                    __CancelCommand = new RelayCommand<GetSettleTranResult>((obj) => Cancel(obj));
                }
                return __CancelCommand;
            }
        }

        private ICommand __RecByCNameCommand;
        public ICommand RecByCNameCommand {
            get {
                if (__RecByCNameCommand == null) {
                    __RecByCNameCommand = new RelayCommand<GetSettleTranResult>((obj) => GetCustomerForST(obj));
                }
                return __RecByCNameCommand;
            }
        }


        private ICommand __CentralCageAuthCommand;
        public ICommand CentralCageAuthCommand {
            get {
                if (__CentralCageAuthCommand == null) {
                    __CentralCageAuthCommand = new RelayCommand<GetSettleTranResult>((obj) => CentralCageAuth(obj));
                }
                return __CentralCageAuthCommand;
            }
        }

        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SETTLETRANLST;
            //@@ModuleTitle = Lang.typeSETTLETRANLST_Core;
            TitleName = Lang.typeSETTLETRANLST_Core;
            base.Set_ViewModel();
        }
        public override void Preload() {
            base.Preload();
            Set_CommandEnable(CommandLst.DelCommand, false);
            this.Run_ResetCommand();
            //var s = SysInfo.GetLoginInfoCtrlParam("CENTRALCAGE_ID");
            __isCentralLogin = (LoginInfo.wCompNo.ToString() == SysInfo.GetLoginInfoCtrlParam("CENTRALCAGE_ID")) ? true : false;

            if (!String.IsNullOrWhiteSpace(ParamIn.bAgentCodeIn)) {
                _spvm.UcAgentCodeVM.wAgentCodeIn = ParamIn.bAgentCodeIn;
                _spvm.wText1 = ParamIn.bData as string;
            }

            //LoadData();
            LoadPeriod();
        }

        public override void Run_ResetCommand() {
            base.Run_ResetCommand();

            string sltVla = _spvm.UcList2VM.SelectedValue;
            var sltloca = _spvm.UcCompanyVM.SelectedLocation;
            string strLoca = _spvm.UcCompanyVM.wLocation;
            var cname = _spvm.wText2;
            var check = _spvm.wCheckBox1;
            // 重置
            _spvm = null;
            SearchPanelVM.UcList2VM.SelectedValue = sltVla;
            SearchPanelVM.UcCompanyVM.SelectedLocation = sltloca;
            _spvm.UcCompanyVM.wLocation = strLoca;
            SearchPanelVM.wText2 = cname;
            SearchPanelVM.wCheckBox1 = check;
            SearchPanelVM.wText1 = LoginInfo.wInputDate.Value.AddMonths(-1).ToString(ConstantString.STR_DATE_YEARMTH);
            SearchPanelVM.UcCompanyVM2.wCompNo = 0;
            SearchPanelVM.UcDateTimePeriodVM.Reset();
            RaisePropertyChanged("SearchPanelVM");
        }
        public override bool Before_SearchCommand() {
            //必需要有一行記錄作檢查
            //if no agent, need 2次授權
            Set_FunctionEvent("wIsInputAgent", (string.IsNullOrEmpty(SearchPanelVM.UcAgentCodeVM.wAgentCodeIn) ? "N" : "Y"), typeof(string));

            SearchStr = _spvm.GetSearchStr();
            __PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            LoadData();
            base.Run_SearchCommand();
            //Check_ActionCodeProcess(ActionType.SEARCH.ToString(), new ModelBase(), this.FunctionCd);

        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            base.px_ProcessAction(pFunctionCd, pActionType, pParam);

            if (pParam.bFunctionCd == AcsAuthFunction.SETTLE_AUTH_DEPT_ROLE.ToString()) {
                //update 中央信貸部CHECKBOX 
                __workingRecord = pParam.bData as GetSettleTranResult;
                __workingRecord.wCentralUpdBy = __centralUpdByUserRID = base.UpdateUserRid ?? 0;
                __centralUpdDt = DateTime.Now;
                //__sender = null;
                //InvokeOperation ioUpdateVwSettleTranCentralUpdByOnly = __wcf.ioUpdateVwSettleTranCentralUpdByOnly(__workingRecord);
                //ioUpdateVwSettleTranCentralUpdByOnly.Completed += ioUpdateVwSettleTranCentralUpdByOnly_Completed;
                //UpdateSettleTran(__workingRecord);
                // } else if (pParam.bFunctionCd == AgentLockType.COMMISSION_PAID_CENTRAL.ToString()) {
                __skipIVRAuthByUserRID = base.UpdateAuthRid;
                __workingRecord.wIVRAuthBy = (__skipIVRAuthByUserRID == null) ? LoginInfo.wIVRAgentCodeIn : __workingRecord.wAgentCodeIn;
                __workingRecord.wIVRAuthDt = (__skipIVRAuthByUserRID == null) ? LoginInfo.wIVRUpdDt : DateTime.UtcNow.AddHours(8);
                UpdateSettleTran(__workingRecord);
            } else {

                //if (__authByUserRID == pUpdateUserRid || __skipIVRAuthByUserRID == pUpdateUserRid) {
                //    AcsUtils.SetHelpMsg(MessageType.Error, Lang.msgErrUpdByEqualAuthBy);
                //    AcsUtils.Busy();
                //    __authByUserRID = null;
                //    __skipIVRAuthByUserRID = null;
                //}

                if (pActionType == ActionType.SEARCH.ToString()) {
                    LoadSettle();
                }
                if (pActionType == ActionType.EDIT.ToString() || pActionType == ActionType.DELETE.ToString()) {
                    if (pActionType == ActionType.EDIT.ToString()) {
                        __workingRecord.wPaidDate = LoginInfo.wInputDate;
                        __workingRecord.wPaidShift = LoginInfo.wInputShift;
                        __workingRecord.wPaidCompNo = LoginInfo.wCompNo;
                        __workingRecord.wPaidCompCName = LoginInfo.wCompCName;
                        __workingRecord.wUpdBy = __workingRecord.wPaidBy = base.UpdateUserRid ?? 0;
                        __workingRecord.wUpdDt = __workingRecord.wPaidDt = DateTime.UtcNow.AddHours(8);
                        __workingRecord.wAuthBy = __authByUserRID;

                        if (__customerRid != 0) {
                            __workingRecord.wCustomerRid = __customerRid;
                        }
                        __workingRecord.wStatus = 'C';

                        if (!String.IsNullOrEmpty(__recByCName)) __workingRecord.wRecByCName = __recByCName;
                        if (!String.IsNullOrEmpty(__remark)) __workingRecord.wRemark = __remark;
                    } else if (pActionType == ActionType.DELETE.ToString()) {
                        __workingRecord.wUpdBy = base.UpdateUserRid ?? 0;
                        __workingRecord.wAuthBy = __authByUserRID;
                        __workingRecord.wUpdDt = DateTime.UtcNow.AddHours(8);
                        __workingRecord.wStatus = 'X';
                        if (!String.IsNullOrEmpty(__cancelRemark)) __workingRecord.wRemarkCancel = __cancelRemark;
                    }
                    //__Action = pActionType;
                    SaveData(__workingRecord, pActionType);
                }
            }
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
            if (pRtnType == PopupResultType.Success) {
                if (pRtn is SettleRemarkComplexModel) {
                    var _obj = pRtn as SettleRemarkComplexModel;
                    var _data = _obj.bData as GetSettleTranResult;

                    _data.wStatus = 'C';
                    _data.wUpdBy = _obj.UpdByUserRid;
                    if (_obj.AuthByUserRID != null) __authByUserRID = _obj.AuthByUserRID;
                    if (_obj.SkipIVRAuthByUserRID != null) __skipIVRAuthByUserRID = _obj.SkipIVRAuthByUserRID;
                    if (!String.IsNullOrEmpty(_obj.Remark)) __remark = _obj.Remark;
                    if (!String.IsNullOrEmpty(_obj.CancelRemark)) __cancelRemark = _obj.CancelRemark;
                    if (!String.IsNullOrEmpty(_obj.RecByCName)) __recByCName = _obj.RecByCName;
                    if (_obj.CustomerRid != null) __customerRid = _obj.CustomerRid ?? 0;
                    ////return;
                    //////__isUpdateFxRateHKD = true; 
                    ////if (String.IsNullOrEmpty(_obj.UpdByActionCode)) {
                    ////    AcsUtils.SetHelpMsg(MessageType.Information, Lang.msgInfoActionCodeRequired);
                    ////    __authByUserRID = null;

                    ////    // try to reopen the window
                    ////    _obj.Closed += _popupSettleRemark_Closed;
                    ////    _obj.Show();
                    ////}
                    //IVR and print must within 15 minutes

                    //SMS (Suncity only)
                    if (LoginInfo.wLineGrp == "") {
                        if (pRtn.bActionType == ActionType.EDIT || pRtn.bActionType == ActionType.INSERT || pRtn.bActionType == ActionType.DELETE) {
                            //vwSettleTran _data = (vwSettleTran)(__btnprintingRecord as Button).DataContext;
                            if (__Commission > 0) {
                                //    PopupSMSPreview_MLang _popupSMS = new PopupSMSPreview_MLang();
                                //    _popupSMS.DataContext = __workingRecord;
                                //    //_popupSMS.tbUpdByActionCode.Password = __updByActionCode;
                                //    _popupSMS.setTemplateMode(AcsSMSTemplateType.SMS_MONTH_END_SETTLE, _data.wUpdBy ?? 1);
                                //    _popupSMS.Show();
                                List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();
                                //List<GetSettleTranDtlSumResult> _commissionPaid = __dataDtlSumLst.Where(q => q.wSettleTranNo == __workingRecord.wSettleTranNo && q.wAgentCodeIn == __workingRecord.wAgentCodeIn).ToList();
                                //string _commStr = "";
                                //if (_commissionPaid.Any()) {
                                //    foreach (var item in _commissionPaid.OrderBy(q => q.wCurrCode).GroupBy(x => x.wCurrCode).Select(x => new { group = x.Key }).ToList()) {
                                //        _commStr = _commStr + item.group + "," + ((_commissionPaid.Where(q => q.wCurrCode == item.group).Sum(q => q.wComm) )).ToString() + "||";
                                //    }
                                //}
                                Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                                _smsModel.wAgentCodeIn = _data.wAgentCodeIn;
                                _smsModel.SMSType = pRtn.bActionType == ActionType.DELETE ? SMSTemplateType.SMS_MONTH_END_SETTLE_CANCEL : SMSTemplateType.SMS_MONTH_END_SETTLE;
                                _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                                _smsModel.ActionType = 'I';
                                _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                                //_smsModel.pSMSSettleTranModel = _data.CastWithPropertyNames<Share.Models.SMS.SMSSettleTranModel>();
                                //_smsModel.pSMSSettleTranModel.wCageCName = LoginInfo.wLineGrpCompCName;
                                //_smsModel.pSMSSettleTranModel.wCageEName = LoginInfo.wLineGrpCompEName;
                                //_smsModel.pSMSSettleTranModel.wCommStr = _commStr;
                                //_smsModel.pSMSSettleTranModel.wPaidByCName = _data.wPaidByCName;
                                //_smsModel.pSMSSettleTranModel.wPaidByEName = _data.wPaidByEName;
                                _smsModel.RowID = _data.RowID;
                                //.Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSIOUModel>()).ToList();
                                smsModelList.Add(_smsModel);
                                BaseSetSMS(smsModelList);
                            }
                        }
                    }


                    if (_data.wIVRAuthBy != null && (DateTime.UtcNow.AddHours(8).Subtract(Convert.ToDateTime(_data.wIVRAuthDt)) >= TimeSpan.FromMinutes(15)) && _obj.bActionType == ActionType.EDIT) {
                        ShowMessage(DialogType.Error, Lang.global_msgErrIVRAuthExpired);
                    } else {
                        //__updByActionCode = _obj.UpdByActionCode;
                        if (_obj.bActionType == ActionType.EDIT) {
                            PrintAndSave(_obj.bActionType.ToString(), _data);
                        }
                    }
                }
                LoadSettle();

            }

        }


        //public override void Run_ListViewExportCommand(object pListView) {
        //    string _tag = Func.GetListViewTag(pListView);
        //    switch (_tag) {
        //        case "GetSettleLocationPeriodResult":
        //            base.Base_ListViewExport<GetSettleLocationPeriodResult>(pListView);
        //            break;
        //        default:
        //            base.Base_ListViewExport<GetSettleTranResult>(pListView);
        //            break;
        //    }
        //}

        #endregion

        #region private function
        private async void UpdateSettleTran(GetSettleTranResult _data) {
            var _rtn = await _repository.SetSettleTran(new List<GetSettleTranResult>() { _data }, 'U');
            if (_rtn == "OK") {
                LoadSettle();
                //Check_ActionCodeProcess(ActionType.EDIT.ToString(), new ModelBase() { bFunctionCd = AgentLockType.COMMISSION_PAID_CENTRAL.ToString() }, this.FunctionCd);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + Environment.NewLine + _rtn);
            }
        }
        private async void SaveData(GetSettleTranResult _data, string __Action) {
            var _rtn = await _repository.SetProcessSettleTran(_data);
            if (_rtn == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);


                if (__Action == ActionType.EDIT.ToString()) {
                    SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                    _symCrpt.Salt = Lang.wSalt;
                    string strExtend = string.Format("pReport={0}&pAgentCodeIns={1}&pYearMth={2}&pCompNo={3}&pLineGrp={4}&pUpdBy={5}&pUseOldFormat={6}&pLocationGrp={7}&" +
                                                     "pIsIncludeSummaryDownDtl={8}&pIsIncludeFoodDrinkBF={9}&pIsIncludeMarkerRpt={10}&pIsIncludeExpenseBF={11}&pIsIncludeMthEndExpense={12}",
                                        "rSalarySummary", __workingRecord.wAgentCodeIn,
                                        __workingRecord.wYearMth,
                                        __workingRecord.wPaidCompNo,
                                        __workingRecord.wLineGrp,
                                        __workingRecord.wPaidBy,
                                        IsMthEndRptUseOldFormat ? "Y" : "N",
                                        __workingRecord.wLocationGrp,
                                        IsIncludeSummaryDownDtl ? "Y" : "N",
                                        IsIncludeFoodDrinkBF ? "Y" : "N",
                                        IsIncludeMarkerRpt ? "Y" : "N",
                                        IsIncludeExpenseBF ? "Y" : "N",
                                        IsIncludeMthEndExpense ? "Y" : "N"
                                        );
                    // --------------------------------------------------------------------------------------------
                    Call_ActiveReport(strExtend, base.FunctionCd);
                }

                LoadSettle();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + Environment.NewLine + _rtn);
            }
        }

        private void CentralCageAuth(GetSettleTranResult _data) {
            __PageAgentCodeIn = _data.wAgentCodeIn;
            Check_ActionCodeProcess(ActionType.EDIT.ToString(), new ModelBase() { bFunctionCd = AcsAuthFunction.SETTLE_AUTH_DEPT_ROLE.ToString(), bData = _data }, this.FunctionCd);
        }
        private async void GetCustomerForST(GetSettleTranResult _data) {
            GetCustomerForSTRt _rt = new GetCustomerForSTRt() { pCustomerRid = _data.wCustomerRid ?? 0 };
            GetCustomerForSTRp _u = await _repository.GetCustomerForST(_rt);
            if (_u.wRecordCount > 0) {
                var _customer = _u.wLst.FirstOrDefault();

                if (_customer != null) {
                    CreatePopup(typeof(UcPhotoEnlargeView), "", new UploadFileModel() {
                        wRefRID = _customer.RowID.ToString(),
                        //wDesc = __docResult.wDesc,
                        //wFile = docResult.wDocName + docResult.wDocExt,
                        RowID = _customer.RowID,
                        wStatus = _customer.wStatus,
                        //wCategory = _customer.wCategory,
                        wByteFile = _u.wByteFileLst != null ? _u.wByteFileLst[0] : null,
                        //wFileExt = __docResult.wDocExt,
                        //wFileName = __docResult.wDocName
                    }, true, ActionType.EDIT);
                }
            } else {
                CreatePopup(typeof(UcPhotoEnlargeView), "", new UploadFileModel() {
                    wRefRID = "0",
                    //wDesc = __docResult.wDesc,
                    //wFile = docResult.wDocName + docResult.wDocExt,
                    RowID = 0,
                    wStatus = ' ',
                    //wCategory = _customer.wCategory,
                    wByteFile = null,
                    //wFileExt = __docResult.wDocExt,
                    //wFileName = __docResult.wDocName
                }, true, ActionType.EDIT);
            }
        }
        private void Reprint(GetSettleTranResult _data) {
            __printType = "Reprint";
            CheckIOUb4Print(_data); // check marker and pass IOUExpireAmount to popupSettleReamrk
        }
        private void Preview(GetSettleTranResult _data) {
            ShowMessage(DialogType.Information, Lang.action_REPORT_type + Lang.global_txtInProgress);
            SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
            _symCrpt.Salt = Lang.wSalt;
            string strExtend = "";

            if (SearchPanelVM.wCheckBox1 == "Y") {
                strExtend = string.Format("pReport={0}&pAgentCodeIns={1}&pYearMth={2}&pCompNo={3}&pLineGrp={4}&pUpdBy={5}&pUseOldFormat={6}&pReprint=1&pPreview=1&pWatermark=PREVIEW&" +
                                          "pLocationGrp={7}&pTryRunMode={8}&" +
                                          "pIsIncludeSummaryDownDtl={9}&pIsIncludeFoodDrinkBF={10}&pIsIncludeMarkerRpt={11}&pIsIncludeExpenseBF={12}&pIsIncludeMthEndExpense={13}&pLangCode={14}&pLocationGrpDtl={15}",
                                  "rSalarySummary", _data.wAgentCodeIn,
                                  _data.wYearMth,
                                  LoginInfo.wCompNo,
                                  LoginInfo.wLineGrp,
                                  _data.wUpdBy,
                                  IsMthEndRptUseOldFormat ? "Y" : "N",
                                  _data.wLocationGrp,
                                  "Y",
                                   IsIncludeSummaryDownDtl ? "Y" : "N",
                                   IsIncludeFoodDrinkBF ? "Y" : "N",
                                   IsIncludeMarkerRpt ? "Y" : "N",
                                   IsIncludeExpenseBF ? "Y" : "N",
                                   IsIncludeMthEndExpense ? "Y" : "N",
                                   LoginInfo.wPrintoutLang,
                                   ""
                                  );
            } else {
                strExtend = string.Format("pReport={0}&pAgentCodeIns={1}&pYearMth={2}&pCompNo={3}&pLineGrp={4}&pUpdBy={5}&pUseOldFormat={6}&pReprint=1&pPreview=1&pWatermark=PREVIEW&pLocationGrp={7}&" +
                                          "pIsIncludeSummaryDownDtl={8}&pIsIncludeFoodDrinkBF={9}&pIsIncludeMarkerRpt={10}&pIsIncludeExpenseBF={11}&pIsIncludeMthEndExpense={12}&pLangCode={13}&pLocationGrpDtl={14}",
                                   "rSalarySummary", _data.wAgentCodeIn,
                                   _data.wYearMth,
                                   LoginInfo.wCompNo,
                                   LoginInfo.wLineGrp,
                                   _data.wUpdBy,
                                   IsMthEndRptUseOldFormat ? "Y" : "N",
                                   _data.wLocationGrp,
                                   IsIncludeSummaryDownDtl ? "Y" : "N",
                                   IsIncludeFoodDrinkBF ? "Y" : "N",
                                   IsIncludeMarkerRpt ? "Y" : "N",
                                   IsIncludeExpenseBF ? "Y" : "N",
                                   IsIncludeMthEndExpense ? "Y" : "N",
                                   LoginInfo.wPrintoutLang,
                                   ""
                               );
            }
            // --------------------------------------------------------------------------------------------
            Call_ActiveReport(strExtend, base.FunctionCd);
        }
        private void PrintAndSave(string actionType, GetSettleTranResult _data) {
            //__workingRecord = _data;
            //Check_ActionCodeProcess(actionType, new ModelBase(), this.FunctionCd);
            if (_data.wStatus == 'C') {
                SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                _symCrpt.Salt = Lang.wSalt;
                string strExtend = string.Format("pReport={0}&pAgentCodeIns={1}&pYearMth={2}&pCompNo={3}&pLineGrp={4}&pUpdBy={5}&pUseOldFormat={6}&pLocationGrp={7}&" +
                                                 "pIsIncludeSummaryDownDtl={8}&pIsIncludeFoodDrinkBF={9}&pIsIncludeMarkerRpt={10}&pIsIncludeExpenseBF={11}&pIsIncludeMthEndExpense={12}",
                                    "rSalarySummary",
                                    _data.wAgentCodeIn,
                                    _data.wYearMth,
                                    _data.wPaidCompNo,
                                    _data.wLineGrp,
                                    _data.wPaidBy,
                                    IsMthEndRptUseOldFormat ? "Y" : "N",
                                    _data.wLocationGrp,
                                    IsIncludeSummaryDownDtl ? "Y" : "N",
                                    IsIncludeFoodDrinkBF ? "Y" : "N",
                                    IsIncludeMarkerRpt ? "Y" : "N",
                                    IsIncludeExpenseBF ? "Y" : "N",
                                    IsIncludeMthEndExpense ? "Y" : "N"
                                    );
                // --------------------------------------------------------------------------------------------
                Call_ActiveReport(strExtend, base.FunctionCd);
            }
        }
        private async void Print(GetSettleTranResult _data) {
            __PageAgentCodeIn = _data.wAgentCodeIn;
            __printType = "Print";
            __isCentralLogin = (LoginInfo.wCompNo.ToString() == SysInfo.GetLoginInfoCtrlParam("CENTRALCAGE_ID")) ? true : false;
            // if central but 1~3 months use normal cage flow          
            __LastMthEndPeriod = getLastMthEndPeriod(_data.wLocationGrp, _data.wSettleLineGrp);
            if (__isCentralLogin && (__LastMthEndPeriod <= Convert.ToDateTime(_data.wYearMth.Insert(4, "-") + "-01").AddMonths(2)))
                __isCentralLogin = false;
            //
            if (__isCentralLogin && _data.wCentralUpdBy == null && (decimal)_data.wRealCommissionCutoffHKD > 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgDoCentralAuthorizeFirst);
            }
            // 中央信貸部 no need auth same agent twice within 30 minutes, need update wAuthBy and wAuthUpdDt
            else if (__isCentralLogin && LoginInfo.wIVRAgentCodeIn == _data.wAgentCodeIn && _data.wAuthBy == null
                && (LoginInfo.wIVRUpdDt ?? DateTime.MinValue).AddMinutes(30) >= DateTime.UtcNow.AddHours(8)) {
                _data.wIVRAuthBy = LoginInfo.wIVRAgentCodeIn;
                _data.wIVRAuthDt = DateTime.UtcNow.AddHours(8);

                var _rtn = await _repository.SetSettleTran(new List<GetSettleTranResult>() { _data }, 'U');
                if (_rtn == "OK") {
                    CheckIOUb4Print(_data);
                } else {
                    ShowMessage(DialogType.Error, String.Format(Lang.global_msgErrorAuthFailed, Lang.wIVRAuthByCName) + Environment.NewLine + _rtn);
                }
            } else {
                CheckIOUb4Print(_data); // check marker and pass IOUExpireAmount to popupSettleReamrk
            }
        }
        private void Cancel(GetSettleTranResult _data) {
            //if (CreatePopup(typeof(SettleRemarkDtlView), "SettleTranLst",
            //                    new SettleRemarkMessage {
            //                        bActionType = ActionType.DELETE,
            //                        bData = _data,
            //                        bFunctionCd = this.FunctionCd,
            //                        CancelRemark = (!String.IsNullOrEmpty(__cancelRemark)) ? __cancelRemark : (!String.IsNullOrEmpty(_data.wRemarkCancel)) ? _data.wRemarkCancel : String.Empty,
            //                        LocationGrp = _data.wLocationGrp,
            //                    }, true, ActionType.DELETE) == true) {
            //    __remark = __cancelRemark = __recByCName = null;
            //}
            CreatePopup(typeof(SettleRemarkComplexDtlView), "SettleTranComplexLst",
                          new SettleRemarkComplexModel {
                              bActionType = ActionType.DELETE,
                              bData = _data,
                              bFunctionCd = this.FunctionCd,

                              CancelRemark = (!String.IsNullOrEmpty(__cancelRemark)) ? __cancelRemark : (!String.IsNullOrEmpty(_data.wRemarkCancel)) ? _data.wRemarkCancel : String.Empty,
                              LocationGrp = "",
                              AgentCodeIn = _data.wAgentCodeIn,
                              YearMth = _data.wYearMth,
                              Guid = _data.wGuid,
                          }, true, ActionType.DELETE);

        }
        private async void CheckIOUb4Print(GetSettleTranResult _data) {
            var _rtn = await _repository.GetAgentSummary_IOUStatus(_data.wAgentCodeIn, "N");
            if (_rtn.msg == "OK") {
                __IOUExpireAmount = (decimal)(_rtn.wLst.Where(q => q.wTranType == "").FirstOrDefault().wIOUExpireAmount ?? 0);
                //外線不用IVR 及 2次授權 
                if (LoginInfo.wLineGrp != "") {
                    PrintOrRePrint(_data);
                } else {
                    if (SearchPanelVM.wCheckBox1 == "Y") {
                        PrintOrRePrint(_data);
                    } else {
                        LoadCheckLastMthEndPeriod(_data);
                    }
                }
            } else {
                ShowMessage(DialogType.Error, "IOU " + Lang.global_msgNoRecord);
            }
        }
        private void PrintOrRePrint(GetSettleTranResult _data) {
            if (_data.wRealCommissionCutoffHKD == null) {
                ShowMessage(DialogType.Caution, "IOU " + Lang.global_msgMissingFxRate);
            } else {
                __Commission = (decimal)_data.wRealCommissionCutoffHKD;
                SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                _symCrpt.Salt = Lang.wSalt;
                if (__printType == "Reprint") {
                    string strExtend = string.Format("pReport={0}&pAgentCodeIns={1}&pYearMth={2}&pCompNo={3}&pLineGrp={4}&pUpdBy={5}&pUseOldFormat={6}&pWatermark=COPY&pLocationGrp={7}&" +
                                                     "pIsIncludeSummaryDownDtl={8}&pIsIncludeFoodDrinkBF={9}&pIsIncludeMarkerRpt={10}&pIsIncludeExpenseBF={11}&pIsIncludeMthEndExpense={12}",
                                        "rSalarySummary", _data.wAgentCodeIn,
                                        _data.wYearMth,
                                        _data.wPaidCompNo,
                                        LoginInfo.wLineGrp,
                                        _data.wPaidBy,
                                        IsMthEndRptUseOldFormat ? "Y" : "N",
                                        _data.wLocationGrp,
                                        IsIncludeSummaryDownDtl ? "Y" : "N",
                                        IsIncludeFoodDrinkBF ? "Y" : "N",
                                        IsIncludeMarkerRpt ? "Y" : "N",
                                        IsIncludeExpenseBF ? "Y" : "N",
                                        IsIncludeMthEndExpense ? "Y" : "N"
                                        );
                    Call_ActiveReport(strExtend, base.FunctionCd);
                } else {
                    //if (CreatePopup(typeof(SettleRemarkDtlView), "SettleTranLst",
                    //    new SettleRemarkMessage {
                    //        bActionType = ActionType.EDIT,
                    //        bData = _data,
                    //        bFunctionCd = this.FunctionCd,


                    //        AgentName = _data.wAgentCName,
                    //        AgentCodeIn = _data.wAgentCodeIn,
                    //        RecByCName = (!String.IsNullOrEmpty(__recByCName)) ? __recByCName : (!String.IsNullOrEmpty(_data.wRecByCName)) ? _data.wRecByCName : String.Empty,
                    //        Remark = (!String.IsNullOrEmpty(__remark)) ? __remark : (!String.IsNullOrEmpty(_data.wRemark)) ? _data.wRemark : String.Empty,
                    //        LocationGrp = _data.wLocationGrp,
                    //        UpdByUserRid = LoginInfo.wUserRid.Value,
                    //        Commission = __Commission,
                    //        IOUExpireAmount = __IOUExpireAmount,
                    //        IsCentralLogin = __isCentralLogin
                    //    }, true, ActionType.EDIT) == true) {
                    CreatePopup(typeof(SettleRemarkComplexDtlView), "SettleTranComplexLst",
                   new SettleRemarkComplexModel {
                       bActionType = ActionType.EDIT,
                       bData = _data,
                       bFunctionCd = this.FunctionCd,


                       AgentName = _data.wAgentCName,
                       AgentCodeIn = _data.wAgentCodeIn,
                       RecByCName = (!String.IsNullOrEmpty(__recByCName)) ? __recByCName : (!String.IsNullOrEmpty(_data.wRecByCName)) ? _data.wRecByCName : String.Empty,
                       Remark = (!String.IsNullOrEmpty(__remark)) ? __remark : (!String.IsNullOrEmpty(_data.wRemark)) ? _data.wRemark : String.Empty,
                       LocationGrp = "",
                       UpdByUserRid = LoginInfo.wUserRid.Value,
                       Commission = __Commission,
                       IOUExpireAmount = __IOUExpireAmount,
                       IsCentralLogin = __isCentralLogin,
                       YearMth = _data.wYearMth,
                       Guid = _data.wGuid,
                   }, true, ActionType.EDIT);


                    __remark = __cancelRemark = __recByCName = null;

                }
            }
        }
        private async void Call_ActiveReport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            GetActiveRptRp _grp = new GetActiveRptRp();
            string _taskKey = Variable.Get_IncrementTaskKey("Report");
            bool _isNoData = false;
            IsBusy = true;

            try {
                GenAccessTokenRp _rp = await _repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    SetTaskInProgress(true, "Pdf", _taskKey, Lang.typeSETTLETRANLST_Core + Lang.global_Salary, true, null, "", "", null);
                    _grp = await _repository.GetActiveReport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0)
                            throw new CustomException(Lang.global_msgNoRecord);
                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.PDF, 0);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg + _grp.msgInfo);
                    }
                } else {
                    //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                }
            } catch (CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
                bool _isShowMsg = (_isNoData) ? false : true;
                bool _isRemoveProgress = (_isNoData) ? true : false;
                SetTaskInProgress(false, "Pdf", _taskKey, Lang.typeSETTLETRANLST_Core + Lang.global_Salary, true, new ModelBase() { bData = _grp.pData, bFunctionCd = pFunctionCd, bActionType = ActionType.PRINT }, "RollsMary.Report.dll", "RollsMary.Report.View.ReportOperationView", null, _isRemoveProgress, _isShowMsg);
            }
        }
        ////private void Open_Files(byte[] pReportArr, string pFunctionCd, ExportFileType pFilesType = ExportFileType.PDF, int filterRowNumber = 0) {
        ////    try {
        ////        // Get temp file name (%TEMP% path)
        ////        string _pathTemp = Path.GetTempPath();
        ////        // Get random file name without extension                
        ////        string _extention = ".pdf";
        ////        string _file = "Pdf";
        ////        if (pFilesType.Equals(ExportFileType.EXCEL)) {
        ////            _extention = ".xlsx";
        ////            _file = "Xls";
        ////        }
        ////        if (!string.IsNullOrWhiteSpace(pFunctionCd))
        ////            _file = pFunctionCd + _file;
        ////        else
        ////            _file += "Report";
        ////        _file += "_" + DateTime.Now.ToString(ConstantString.STR_RPT_DATETIME);
        ////        // Get file path
        ////        string _path = Path.Combine(_pathTemp, _file + _extention);

        ////        File.WriteAllBytes(_path, pReportArr);

        ////        Process _process = new Process();
        ////        _process.StartInfo.FileName = _path;
        ////        _process.Start();

        ////    }
        ////    catch (Exception) {
        ////        throw;
        ////    }
        ////}

        private async void LoadCheckLastMthEndPeriod(GetSettleTranResult _data) {
            var _rtn = await _repository.GetMthEndPeriod(LoginInfo.wLineGrp);
            if (_rtn != null) {
                if (Convert.ToInt32(_data.wYearMth) > _rtn && _rtn.Value != 0) {
                    ShowMessage(DialogType.Error, "IOU " + Lang.global_msgMthEndPrepare);
                } else {
                    PrintOrRePrint(_data);
                }
            }
        }


        private void Manage() {
            ModelBase _param = new ModelBase() { bData = SettleTranLst, bActionType = ActionType.EDIT, bFunctionCd = ViewModelCode.SETTLETRANADMINMODE };
            CreatePopup(typeof(SettleTranAdminModeView), "SettleTranAdminMode", _param, true, _param.bActionType);
        }

        private void EditPeriod() {
            CreatePopup(typeof(SettleLocationPeriodDtlView), "SettleTranLst", new ModelBase { }, true, ActionType.EDIT);
        }
        void _spvm_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wCheckBox1":
                    SettleTranLst = null;
                    break;
            }
        }
        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadSettle();
                    }
                    break;
            }
        }
        private async void LoadData() {
            int _num = 0;
            if (String.IsNullOrEmpty(SearchPanelVM.wText1) && SearchPanelVM.UcAgentCodeVM.AgentData == null) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoYearMthOrAgentRequired);
                return;
            } else if ((SearchPanelVM.wText1.Length != 6 || !int.TryParse(SearchPanelVM.wText1, out _num)) && SearchPanelVM.UcAgentCodeVM.AgentData == null) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoYearMthWrong);
                return;
            }

            if (!String.IsNullOrEmpty(SearchPanelVM.wText1) && (SearchPanelVM.wText1.Length != 6 || !int.TryParse(SearchPanelVM.wText1, out _num))) {
                var _rtn = await _repository.GetCommissionCard(SearchPanelVM.wText1);
                if (_rtn.msg == "OK") {
                    if (LoginInfo.wCompGroupID != "SUNCITY" || _rtn.wHasCard) {
                        LoadCheckLastMthEndPeriod_BeforeFilter();
                    } else {
                        ShowMessage(DialogType.Caution, Lang.global_msgInfoCommissionCardNotExists);
                    }
                }
            } else {
                LoadCheckLastMthEndPeriod_BeforeFilter();
            }

        }

        private async void LoadCheckLastMthEndPeriod_BeforeFilter() {
            var _rtn = await _repository.GetMthEndPeriod(LoginInfo.wLineGrp);
            if (_rtn != null) {
                bool _passCheck = true;
                bool _needAuth = false;
                if (LoginInfo.wLineGrp == "") {
                    DateTime _dt = Convert.ToDateTime(String.IsNullOrEmpty(SearchPanelVM.wText1) ? "1900-01-01" : SearchPanelVM.wText1.Insert(4, "-") + "-01");

                    if (SearchPanelVM.wCheckBox1 == "Y" && (_dt <= Convert.ToDateTime(_rtn.ToString().Insert(4, "-") + "-01"))) {
                        ShowMessage(DialogType.Caution, String.Format(Lang.global_msgInfoPreviewPeriodOnly,
                            Convert.ToDateTime(_rtn.Value.ToString().Insert(4, "-") + "-01").AddMonths(1).ToString(ConstantString.STR_DATE_YEARMTH)));
                        _passCheck = false;
                    }
                    //if no agent, need 2次授權
                    else if (SearchPanelVM.UcAgentCodeVM.AgentData == null) {
                        _passCheck = true;
                        _needAuth = true;
                    }
                    //period less than LastMthEndPeriod must input agent
                    else if (!(SearchPanelVM.wCheckBox1 == "Y") && _dt <= Convert.ToDateTime(_rtn.Value.ToString().Insert(4, "-") + "-01") && SearchPanelVM.UcAgentCodeVM.AgentData == null) {
                        ShowMessage(DialogType.Caution, Lang.global_msgInfoAgentRequired);

                        //AcsUtils.Busy();
                        _passCheck = false;
                    }

                    //取消出佣必須二次授權 // maybe not in use
                    if (PageActionType == ActionType.DELETE) {
                        _needAuth = true;
                    }

                    if (_passCheck) {
                        //#if DEBUG
                        _needAuth = false;
                        //#endif
                        if (_needAuth == true) {
                            Check_ActionCodeProcess(ActionType.SEARCH.ToString(), new ModelBase(), this.FunctionCd);
                            ////vwSettleTran _rec = new vwSettleTran();
                            ////PopupAuthBy _popupAuth = new PopupAuthBy(_rec, null);
                            ////_popupAuth.AuthEntry = (AcsShared.PageParam.Action == AcsPageAction.Delete) ? AgentLockType.COMMISSION_CANCEL : AgentLockType.COMMISSION_SRC;
                            ////_popupAuth.FromButton = sender;
                            ////_popupAuth.Closed += _popupAuth_Closed;
                            ////_popupAuth.Show();
                            ////_popupAuth.ucActionCode.Focus();
                        } else {
                            //LoadSettle();
                            _UcPagerVM.PageNum = 1;
                        };
                    }
                } else {
                    //LoadSettle();
                    _UcPagerVM.PageNum = 1;
                }
            }

        }

        private async void LoadSettle() {
            try {
                IsBusy = true;
                var _rt1 = new GetSettleTranDtlSumRt() {
                    pYearMth = SearchPanelVM.wText1,
                    pSettleTranNo = "",
                    pAgentCodeIn = "",
                    pLocationGrp = "",
                    pLineGrp = LoginInfo.wLineGrp,
                    pTryRun = SearchPanelVM.wCheckBox1,
                    pType = "H_Paid"
                };
                var _rtn1 = await _repository.GetSettleTranDtlSum(_rt1);
                if (_rtn1.msg == "OK") {
                    __dataDtlSumLst = _rtn1.wLst.ToList();
                    SettleTranDtlSumLst = new ObservableCollection<GetSettleTranDtlSumResult>(_rtn1.wLst);

                    var _rt = new GetSettleTranRt() {
                        pYearMth = SearchPanelVM.wText1,
                        pUserLineGrp = LoginInfo.wLineGrp,
                        pLocationGrp = SearchPanelVM.UcCompanyVM.SelectedLocation != null ? SearchPanelVM.UcCompanyVM.SelectedLocation.wLocationGrp : "",
                        pAgentCodeIn = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn,
                        pPaidCompNo = SearchPanelVM.UcCompanyVM2.SelectedCompany != null ? SearchPanelVM.UcCompanyVM2.SelectedCompany.wCompNo : 0,
                        pAgentCName = SearchPanelVM.wText2,
                        pPaidDtFrom = SearchPanelVM.UcDateTimePeriodVM.wFmDate,
                        pPaidDtTo = SearchPanelVM.UcDateTimePeriodVM.wToDate,
                        pStatus = SearchPanelVM.UcList1VM.SelectedItem.Key,
                        pShowType = SearchPanelVM.UcList2VM.SelectedItem.Key,
                        pIsTryRun = SearchPanelVM.wCheckBox1 == "Y",
                        bPageNum = _UcPagerVM.PageNum,
                        bPageSize = _UcPagerVM.PageSize
                    };
                    var _rtn = await _repository.GetSettleTran(_rt);
                    if (_rtn.msg == "OK" && _rtn.wRecordCount > 0) {

                        SettleTranLst = new ObservableCollection<GetSettleTranResult>(_rtn.wLst);
                        _UcPagerVM.RecordCount = SettleTranLst.FirstOrDefault().wCnt ?? 0;
                        foreach (var _data in SettleTranLst) {
                            _data.wCancelEnabled = _data.wPaidCompNo == LoginInfo.wCompNo;
                            if (_data.wIsTryRun == null || !_data.wIsTryRun.Value) {
                                //Show 多個貨幣佣金
                                List<GetSettleTranDtlSumResult> _commissionPaid = __dataDtlSumLst.Where(q => q.wSettleTranNo == _data.wSettleTranNo && q.wAgentCodeIn == _data.wAgentCodeIn).Where(q => q.wComm > 0).ToList();
                                string _commissionCutoff = "";
                                if (_commissionPaid.Any()) {
                                    //_commissionCurrCode = Lang.txtCommission_Curr + Environment.NewLine;
                                    foreach (var item in _commissionPaid.OrderBy(q => q.wCurrCode).GroupBy(x => x.wCurrCode).Select(x => new { group = x.Key }).ToList()) {
                                        _commissionCutoff = _commissionCutoff + item.group + ":" + ((_commissionPaid.Where(q => q.wCurrCode == item.group).Sum(q => q.wComm)) / 10000).ToString(ConstantString.STR_AMT_FORMAT) + " ";
                                    }
                                }
                                _data.wCommissionCutOff10KText = (_data.wCommissionCutoffHKD != null ? Lang.txtPaidByMacau + " " : "") + _commissionCutoff;

                                // Setting base on Status
                                _data.wPrintVisibility = (_data.wStatus == 'O') ? Visibility.Visible : Visibility.Collapsed;
                                _data.wReprintVisibility = (_data.wStatus == 'C') ? Visibility.Visible : Visibility.Collapsed;
                                _data.wCancelVisibility = (_data.wStatus == 'C') ? Visibility.Visible : Visibility.Collapsed;
                                _data.wCentralCageAuthVisibility = (__isCentralLogin == true) ? Visibility.Visible : Visibility.Collapsed;
                                _data.wPrintEnabled = true;
                                _data.wCancelEnabled = true;

                                // Setting base on Location (not same locationgrp and not foreign Commission 取 from macau)
                                if (LoginInfo.wCompLocationGrp != _data.wLocationGrp &&
                                    LoginInfo.wCompLocationGrp != "mac01" && LoginInfo.wCompLocationGrp == _data.wLocationGrp && _data.wCommissionCutoffHKD > 0) {
                                    _data.wPrintVisibility = Visibility.Collapsed;
                                    _data.wReprintVisibility = Visibility.Collapsed;
                                    _data.wCancelVisibility = Visibility.Collapsed;
                                    _data.wCentralCageAuthVisibility = Visibility.Collapsed;
                                }
                                if (LoginInfo.wCompLocationGrp != "mac01" && LoginInfo.wCompLocationGrp == _data.wLocationGrp && _data.wCommissionCutoffHKD > 0) {
                                    _data.wPrintVisibility = Visibility.Collapsed;
                                    _data.wReprintVisibility = Visibility.Collapsed;
                                    _data.wCancelVisibility = Visibility.Collapsed;
                                    _data.wCentralCageAuthVisibility = Visibility.Collapsed;
                                }
                                // if Central Cage Login and the Central Auth and IVR Auth is null
                                if (__isCentralLogin && (_data.wCentralUpdBy == null || _data.wIVRAuthBy == null)) {
                                    _data.wPrintEnabled = false;
                                    _data.wCancelEnabled = false;
                                }
                                // if Central Cage Login and same IVRAgentCodeIn can skip IVR (within 30 minutes)
                                if (__isCentralLogin && _data.wIVRAuthBy == null && _data.wAgentCodeIn == LoginInfo.wIVRAgentCodeIn
                                    && (LoginInfo.wIVRUpdDt ?? DateTime.MinValue).AddMinutes(30) >= DateTime.UtcNow.AddHours(8)) {
                                    _data.wPrintEnabled = true;
                                    _data.wCancelEnabled = true;
                                }
                                //------------------------------------------------------------------------
                                __LastMthEndPeriod = getLastMthEndPeriod(_data.wLocationGrp, _data.wSettleLineGrp);
                                if (__isCentralLogin && (__LastMthEndPeriod <= Convert.ToDateTime(_data.wYearMth.Insert(4, "-") + "-01").AddMonths(2))) {
                                    // if Central Cage Login and Settle (1-3個月)
                                    _data.wPrintEnabled = true;
                                    _data.wCentralCageAuthVisibility = Visibility.Collapsed;
                                } else if (__isCentralLogin && (__LastMthEndPeriod > Convert.ToDateTime(_data.wYearMth.Insert(4, "-") + "-01").AddMonths(5))
                                                && Convert.ToDateTime(_data.wYearMth.Insert(4, "-") + "-01") < Convert.ToDateTime("2014-01-01")) {
                                    // if Central Cage Login and Settle < 6個月 and eailer than 2014-01
                                    _data.wPrintVisibility = Visibility.Collapsed;
                                    _data.wCancelVisibility = Visibility.Collapsed;
                                    _data.wCentralCageAuthVisibility = Visibility.Collapsed;
                                } else if (!__isCentralLogin && (__LastMthEndPeriod > Convert.ToDateTime(_data.wYearMth.Insert(4, "-") + "-01").AddMonths(2))) {
                                    // or not Central Cage Login and Settle < 3個月
                                    _data.wPrintVisibility = Visibility.Collapsed;
                                    _data.wCancelVisibility = Visibility.Collapsed;
                                }
                                //------------------------------------------------------------------------
                                // Commission <=0 and not 外線
                                if (_data.wCommissionCutoff <= 0 && (_data.wCommissionCutoffHKD ?? 0) <= 0 && LoginInfo.wLineGrp == "") {
                                    _data.wPrintVisibility = Visibility.Collapsed;
                                    _data.wCancelVisibility = Visibility.Collapsed;
                                }
                            } else {
                                _data.wPrintVisibility = Visibility.Collapsed;
                                _data.wReprintVisibility = Visibility.Collapsed;
                                _data.wCancelVisibility = Visibility.Collapsed;

                                //Show 多個貨幣佣金
                                List<GetSettleTranDtlSumResult> _commissionPaid = __dataDtlSumLst.Where(q => q.wSettleTranNo == _data.wSettleTranNo && q.wAgentCodeIn == _data.wAgentCodeIn).ToList();
                                string _commissionCutoff = "";
                                if (_commissionPaid.Any()) {
                                    //_commissionCurrCode = Lang.txtCommission_Curr + Environment.NewLine;
                                    foreach (var item in _commissionPaid.OrderBy(q => q.wCurrCode).GroupBy(x => x.wCurrCode).Select(x => new { group = x.Key }).ToList()) {
                                        _commissionCutoff = _commissionCutoff + item.group + ":" + ((_commissionPaid.Where(q => q.wCurrCode == item.group).Sum(q => q.wComm)) / 10000).ToString(ConstantString.STR_AMT_FORMAT) + " ";
                                    }
                                }
                                _data.wCommissionCutOff10KText = (_data.wCommissionCutoffHKD != null ? Lang.txtPaidByMacau + " " : "") + _commissionCutoff;
                            }

                        }
                        //if (SearchPanelVM.wCheckBox1 == "Y") {

                        //    IsCentralUpdByVisable = "N";
                        //    IsCentralAuthVisable = "N";

                        //} else {
                        //    IsCentralUpdByVisable = __isCentralLogin ? "Y" : "N";
                        //    IsCentralAuthVisable = __isCentralLogin ? "Y" : "N";
                        //}

                        HideColumns = SearchPanelVM.wCheckBox1 == "Y" ? "1,17," : __isCentralLogin ? "" : "1,17,";

                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }


                    } else {
                        if (SettleTranLst != null) SettleTranLst.Clear();
                        ShowMessage(DialogType.Caution, Lang.global_msgNoRecord);

                        _UcPagerVM.RecordCount = 0;
                    }
                }

                LoadCommissionSummary();
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadCommissionSummary() {
            var _rt2 = new GetCommissionSummaryRt() {
                pYearMth = SearchPanelVM.wText1,
                pUserLineGrp = LoginInfo.wLineGrp,
                pLocationGrp = SearchPanelVM.UcCompanyVM.SelectedLocation != null ? SearchPanelVM.UcCompanyVM.SelectedLocation.wLocationGrp : "",
                pAgentCodeIn = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn ?? "",
                pAgentCName = SearchPanelVM.wText2 ?? "",
                pPaidCompNo = SearchPanelVM.UcCompanyVM2.SelectedCompany != null ? SearchPanelVM.UcCompanyVM2.SelectedCompany.wCompNo : 0,
                pPaidDateFrom = SearchPanelVM.UcDateTimePeriodVM.wFmDate,
                pPaidDateTo = SearchPanelVM.UcDateTimePeriodVM.wToDate,
                pStatus = SearchPanelVM.UcList1VM.SelectedItem.Key,
                pShowType = SearchPanelVM.UcList2VM.SelectedItem.Key,
                pIsTryRun = SearchPanelVM.wCheckBox1
            };

            SettledCommission_Local = OutstandingCommission_Local = SettledCommission_Macau = OutstandingCommission_Macau = AllCommission_Local = AllCommission_Macau = "";
            var _rtn2 = await _repository.GetCommissionSummary(_rt2);
            if (_rtn2.msg == "OK") {
                CommissionSummaryLst = new ObservableCollection<GetCommissionSummaryResult>(_rtn2.wLst);
                List<CommissionSummary> _dataLstGrpSum = new List<CommissionSummary>();
                var _localLocationGrp = SearchPanelVM.UcCompanyVM.SelectedLocation.wLocationGrp;
                if (_localLocationGrp == "mac01") {
                    foreach (var item in CommissionSummaryLst.Where(w => w.wLocationGrp == _localLocationGrp && w.wLocationGrp_SalaryOut == _localLocationGrp).OrderBy(o => o.wLocationGrp).ThenBy(o => o.wCurrCode)) {
                        // Local
                        if (item.wStatus == "C") {
                            SettledCommission_Local = SettledCommission_Local + ((SettledCommission_Local != "") ? Environment.NewLine : "") +
                                                       item.wLocationName + ": " + item.wCurrCodeCName + ((item.wPaidComm ?? 0) / Utils.AmtBase()).ToString(ConstantString.STR_AMT_FORMAT);
                        }
                        if (item.wStatus == "O") {
                            OutstandingCommission_Local = OutstandingCommission_Local + ((OutstandingCommission_Local != "") ? Environment.NewLine : "") +
                                                       item.wLocationName + ": " + item.wCurrCodeCName + ((item.wPaidComm ?? 0) / Utils.AmtBase()).ToString(ConstantString.STR_AMT_FORMAT);
                        }

                    }

                    foreach (var item in CommissionSummaryLst.Where(w => w.wLocationGrp != _localLocationGrp && w.wLocationGrp_SalaryOut == "mac01").OrderBy(o => o.wLocationGrp).ThenBy(o => o.wCurrCode)) {
                        // Macau
                        if (item.wStatus == "C") {
                            SettledCommission_Macau = SettledCommission_Macau + ((SettledCommission_Macau != "") ? Environment.NewLine : "") +
                                                       item.wLocationName + ": " + item.wCurrCodeCName + ((item.wPaidComm ?? 0) / Utils.AmtBase()).ToString(ConstantString.STR_AMT_FORMAT);
                        }
                        if (item.wStatus == "O") {
                            OutstandingCommission_Macau = OutstandingCommission_Macau + ((OutstandingCommission_Macau != "") ? Environment.NewLine : "") +
                                                       item.wLocationName + ": " + item.wCurrCodeCName + ((item.wPaidComm ?? 0) / Utils.AmtBase()).ToString(ConstantString.STR_AMT_FORMAT);
                        }
                    }

                    _dataLstGrpSum = CommissionSummaryLst.GroupBy(x => new { wLocationGrp = x.wLocationGrp, wLocationGrp_SalaryOut = x.wLocationGrp_SalaryOut, wCurrCode = x.wCurrCode })
                                            .Select(g => new CommissionSummary() {
                                                wCurrCode = g.First().wCurrCode,
                                                wCurrCodeName = g.First().wCurrCodeCName,
                                                wLocationGrp = g.First().wLocationGrp,
                                                wLocationName = g.First().wLocationName,
                                                wLocationGrp_SalaryOut = g.First().wLocationGrp_SalaryOut,
                                                wLocationName_SalaryOut = g.First().wLocationName_SalaryOut,
                                                wCommissionCutoff_All = g.Sum(a => a.wPaidComm ?? 0),
                                                wCommissionCutoffHKD_All = g.Sum(a => a.wPaidComm ?? 0)
                                            }).ToList();

                    AllCommission_Local = AllCommission_Macau = "";
                    foreach (var item in _dataLstGrpSum.OrderBy(o => o.wLocationGrp).ThenBy(o => o.wCurrCode)) {
                        if (item.wLocationGrp == _localLocationGrp && item.wLocationGrp_SalaryOut == _localLocationGrp) {
                            AllCommission_Local = AllCommission_Local + ((AllCommission_Local != "") ? Environment.NewLine : "") +
                                                   item.wLocationName + ": " + item.wCurrCodeName + (item.wCommissionCutoff_All / Utils.AmtBase()).ToString(ConstantString.STR_AMT_FORMAT);

                        }
                        if (item.wLocationGrp != _localLocationGrp && item.wLocationGrp_SalaryOut == "mac01") {
                            AllCommission_Macau = AllCommission_Macau + ((AllCommission_Macau != "") ? Environment.NewLine : "") +
                                                            item.wLocationName + ": " + item.wCurrCodeName + (item.wCommissionCutoffHKD_All / Utils.AmtBase()).ToString(ConstantString.STR_AMT_FORMAT);
                        }

                    }
                } else {
                    foreach (var item in CommissionSummaryLst.Where(w => w.wLocationGrp == _localLocationGrp && w.wLocationGrp_SalaryOut == _localLocationGrp).OrderBy(o => o.wLocationGrp).ThenBy(o => o.wCurrCode)) {
                        // Local
                        if (item.wStatus == "C") {
                            SettledCommission_Local = SettledCommission_Local + ((SettledCommission_Local != "") ? Environment.NewLine : "") +
                                                       item.wLocationName + ": " + item.wCurrCodeCName + ((item.wPaidComm ?? 0) / Utils.AmtBase()).ToString(ConstantString.STR_AMT_FORMAT);
                        }
                        if (item.wStatus == "O") {
                            OutstandingCommission_Local = OutstandingCommission_Local + ((OutstandingCommission_Local != "") ? Environment.NewLine : "") +
                                                       item.wLocationName + ": " + item.wCurrCodeCName + ((item.wPaidComm ?? 0) / Utils.AmtBase()).ToString(ConstantString.STR_AMT_FORMAT);
                        }

                    }

                    foreach (var item in CommissionSummaryLst.Where(w => w.wLocationGrp == _localLocationGrp && w.wLocationGrp_SalaryOut == "mac01").OrderBy(o => o.wLocationGrp).ThenBy(o => o.wCurrCode)) {
                        // Macau
                        if (item.wStatus == "C") {
                            SettledCommission_Macau = SettledCommission_Macau + ((SettledCommission_Macau != "") ? Environment.NewLine : "") +
                                                       item.wLocationName + ": " + item.wCurrCodeCName + ((item.wPaidComm ?? 0) / Utils.AmtBase()).ToString(ConstantString.STR_AMT_FORMAT);
                        }
                        if (item.wStatus == "O") {
                            OutstandingCommission_Macau = OutstandingCommission_Macau + ((OutstandingCommission_Macau != "") ? Environment.NewLine : "") +
                                                       item.wLocationName + ": " + item.wCurrCodeCName + ((item.wPaidComm ?? 0) / Utils.AmtBase()).ToString(ConstantString.STR_AMT_FORMAT);
                        }
                    }

                    _dataLstGrpSum = CommissionSummaryLst.GroupBy(x => new { wLocationGrp = x.wLocationGrp, wLocationGrp_SalaryOut = x.wLocationGrp_SalaryOut, wCurrCode = x.wCurrCode })
                                            .Select(g => new CommissionSummary() {
                                                wCurrCode = g.First().wCurrCode,
                                                wCurrCodeName = g.First().wCurrCodeCName,
                                                wLocationGrp = g.First().wLocationGrp,
                                                wLocationName = g.First().wLocationName,
                                                wLocationGrp_SalaryOut = g.First().wLocationGrp_SalaryOut,
                                                wLocationName_SalaryOut = g.First().wLocationName_SalaryOut,
                                                wCommissionCutoff_All = g.Sum(a => a.wPaidComm ?? 0),
                                                wCommissionCutoffHKD_All = g.Sum(a => a.wPaidComm ?? 0)
                                            }).ToList();

                    AllCommission_Local = AllCommission_Macau = "";
                    foreach (var item in _dataLstGrpSum.OrderBy(o => o.wLocationGrp).ThenBy(o => o.wCurrCode)) {
                        if (item.wLocationGrp == _localLocationGrp && item.wLocationGrp_SalaryOut == _localLocationGrp) {
                            AllCommission_Local = AllCommission_Local + ((AllCommission_Local != "") ? Environment.NewLine : "") +
                                                   item.wLocationName + ": " + item.wCurrCodeName + (item.wCommissionCutoff_All / Utils.AmtBase()).ToString(ConstantString.STR_AMT_FORMAT);

                        }
                        if (item.wLocationGrp == _localLocationGrp && item.wLocationGrp_SalaryOut == "mac01") {
                            AllCommission_Macau = AllCommission_Macau + ((AllCommission_Macau != "") ? Environment.NewLine : "") +
                                                            item.wLocationName + ": " + item.wCurrCodeName + (item.wCommissionCutoffHKD_All / Utils.AmtBase()).ToString(ConstantString.STR_AMT_FORMAT);
                        }

                    }
                }

            } else {
                ShowMessage(DialogType.Error, _rtn2.msg);
            }
        }

        private async void LoadPeriod() {
            IsPeriodBusy = true;
            try {
                var _rtn = await _repository.GetSettleLocationPeriod(LoginInfo.wLineGrp, LoginInfo.wCompLocationGrp);
                if (_rtn.msg == "OK") {
                    PeriodLst = new ObservableCollection<GetSettleLocationPeriodResult>(_rtn.wLst);
                }
            } finally {
                IsPeriodBusy = false;
            }
        }

        private DateTime getLastMthEndPeriod(string pLocationGrp, string pSettleLineGrp) {

            string _itemCode = LoginInfo.wLineGrp == "" ? "MTHEND_READYPERIOD" : "MTHEND_READYPERIOD" + "_" + pSettleLineGrp;
            var _item = PeriodLst.Where(q => q.wLocationGrp == pLocationGrp && q.wItemCode == _itemCode).FirstOrDefault();
            if (_item == null) {
                return DateTime.MinValue;
            } else {
                return Convert.ToDateTime(_item.wYearMth.Insert(4, "-") + "-01");
            }
        }


        #endregion
    }
}
