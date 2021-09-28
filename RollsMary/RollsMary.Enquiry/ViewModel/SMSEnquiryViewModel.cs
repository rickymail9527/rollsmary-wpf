using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.View.Popup;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Enquiry.EnquiryService;
using RollsMary.Enquiry.Service;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Enquiry.ViewModel {
    public class SMSEnquiryViewModel : ViewModelBase {

        public override void Cleanup() {
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            if (_spvm != null) {
                _spvm.Cleanup();
                _spvm.EnableRegister -= EnableRegister_KeyDown;
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SMSEnquiryViewModel>(TypeKey);
        }

        #region properties

        private IEnquiryRepository __repository;
        private string __smsType;
        private string __actionDesc;
        private bool __searchSeqNo;
        private string __actionType;

        #endregion

        public SMSEnquiryViewModel(IEnquiryRepository repository) {
            __repository = repository;
            SearchSMSSeqNoCommand = new RelayCommand(OnSearchSMSData);
            ResendSMSCommand = new RelayCommand<GetSMSDtlResult>(OnResendSMS);
            SMSCommand = new RelayCommand(OnSendSMS);
            ShowTelCommand = new RelayCommand(OnShowTel);

            __searchSeqNo = false;
            wYearMax = wYear = DateTime.UtcNow.AddHours(8).Year;
            wMonth = DateTime.UtcNow.AddHours(8).Month;
            /*暫時不用
            if (Utils.GetLoginInfoCtrlParam("SHOW_SMS_SEQNO") == "Y") {
                VisBrdSmsSeqNo = Visibility.Visible;
            }
             */
        }

        #region getter and setter

        private ObservableCollection<GetSMSResult> _SMSLst;
        public ObservableCollection<GetSMSResult> SMSLst { get { return _SMSLst; } set { Set(() => SMSLst, ref _SMSLst, value); } }

        private ObservableCollection<GetSMSDtlResult> _SMSDtl;
        public ObservableCollection<GetSMSDtlResult> SMSDtl { get { return _SMSDtl; } set { Set(() => SMSDtl, ref _SMSDtl, value); } }

        private ObservableCollection<GetSMSMessageLangResult> _SMSMsgLst;
        public ObservableCollection<GetSMSMessageLangResult> SMSMsgLst { get { return _SMSMsgLst; } set { Set(() => SMSMsgLst, ref _SMSMsgLst, value); } }

        private GetSMSResult _SMSResult;
        public GetSMSResult SMSResult {
            get { return _SMSResult; }
            set {
                Set(() => SMSResult, ref _SMSResult, value);
                wIsVisTel = false;
                LoadSMSDtl();
                LoadSMSDtlMsg();
            }
        }

        private List<Option> _SMSStatusType = SMSStatusLst.Options;
        public List<Option> SMSStatusType { get { return _SMSStatusType; } set { Set(() => SMSStatusType, ref _SMSStatusType, value); } }

        private bool _wIsVisTel = false;
        public bool wIsVisTel { get { return _wIsVisTel; } set { Set(() => wIsVisTel, ref _wIsVisTel, value); } }

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<SearchPanelModel>();
                    //公司
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Company,
                        pCompIsShowAllLocation = false,
                        pCompIsShowComp = false,
                        pCompIsShowCurrCode = false,
                        pCompIsShowLocation = false,
                        pVisibility = true,
                        pSeq = 1,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    //戶口
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.AgentCode,
                        pVisibility = true,
                        pAgentCode_Text = Lang.global_txtAgent,
                        pSeq = 2,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    //日期
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.DateTimePeriod,
                        pDatePeriod_txtDatePeriod = Lang.wDate,
                        pVisibility = true,
                        pSeq = 3,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    //搜索類型
                    List<Option> options1 = BaseIsTelB ? SMSTypeLst.TelBOptions : SMSTypeLst.Options;
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList1,
                        pVisibility = true,
                        pSeq = 4,
                        pUcList_ItemList = options1,
                        pUcList_ItemListName = Lang.global_txtSearchType,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    //短訊內容
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Text1,
                        pVisibility = false,
                        pSeq = 5,
                        pText_Text = Lang.txtSMSContent,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    //狀態
                    List<Option> options2 = SMSStatus.OptionsAll;
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList2,
                        pVisibility = true,
                        pSeq = 6,
                        pUcList_ItemList = options2,
                        pUcList_ItemListName = Lang.wStatus,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    //電話
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Text2,
                        pVisibility = true,
                        pSeq = 7,
                        pText_Text = Lang.wTel,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Text6,
                        pVisibility = true,
                        pSeq = 8,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    InitSearchPanel();
                    _spvm.UcAgentCodeVM.PropertyChanged += UcAgentCodeVM_PropertyChanged;
                    _spvm.EnableRegister += EnableRegister_KeyDown;
                }
                return _spvm;
            }
        }

        private bool _IsEnableSMSManual = false;

        public bool IsEnableSMSManual {
            get { return _IsEnableSMSManual; }
            set { Set(() => IsEnableSMSManual, ref _IsEnableSMSManual, value); }
        }


        #region 訊息唯一碼

        private UcCompanyViewModel _UcCompanyVM;
        public UcCompanyViewModel UcCompanyVM {
            get {
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new UcCompanyViewModel();
                    _UcCompanyVM.IsShowAllCompany = false;
                    _UcCompanyVM.IsShowAllLocation = false;
                    _UcCompanyVM.IsShowComp = false;
                    _UcCompanyVM.IsShowCurrCode = false;
                    _UcCompanyVM.IsShowLocation = false;
                }
                return _UcCompanyVM;
            }
        }

        private UcPagerViewModel _UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PageSize = 15;
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        private Visibility _VisBrdSmsSeqNo = Visibility.Collapsed;
        public Visibility VisBrdSmsSeqNo { get { return _VisBrdSmsSeqNo; } set { Set(() => VisBrdSmsSeqNo, ref _VisBrdSmsSeqNo, value); } }

        private string _wSmsNo;
        public string wSmsNo { get { return _wSmsNo; } set { Set(() => wSmsNo, ref _wSmsNo, value); } }

        private int _wYear;
        public int wYear { get { return _wYear; } set { Set(() => wYear, ref _wYear, value); } }

        private int _wMonth;
        public int wMonth { get { return _wMonth; } set { Set(() => wMonth, ref _wMonth, value); } }

        private int _wSeqNo;
        public int wSeqNo { get { return _wSeqNo; } set { Set(() => wSeqNo, ref _wSeqNo, value); } }

        private bool _IsDtlBusy;
        public bool IsDtlBusy { get { return _IsDtlBusy; } set { Set(() => IsDtlBusy, ref _IsDtlBusy, value); } }

        private bool _IsMsgBusy;
        public bool IsMsgBusy { get { return _IsMsgBusy; } set { Set(() => IsMsgBusy, ref _IsMsgBusy, value); } }

        public int _wYearMax;
        public int wYearMax { get { return _wYearMax; } set { Set(() => wYearMax, ref _wYearMax, value); } }

        #endregion

        #endregion

        #region ICommand
        public ICommand SearchSMSSeqNoCommand { get; set; }

        public ICommand SMSCommand { get; set; }

        public ICommand ResendSMSCommand { get; set; }

        public ICommand ShowTelCommand { get; set; }

        #endregion

        #region public functions

        public override void Preload() {
            InitControl();
            InitPage();
            base.Preload();
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SMSENQUIRY;
            ModuleTitle = "SMSEnquiry";
            base.TitleName = Lang.typeSMSENQUIRY_Core;
            base.Set_ViewModel();
        }

        public override void Run_ResetCommand() {
            InitSearchPanel();
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            __PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            __searchSeqNo = false;

            _UcPagerVM.PageNum = 1;

            base.Run_SearchCommand();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == "SMS_MANUAL") {
                CreatePopup(typeof(PopupSMSPreviewView), SMSTemplateType.SMS_MANUAL.ToString(), new ModelBase() { });
            } else if (pActionType == "SEARCH_TEL") {
                wIsVisTel = true;
            } else {
                if (__searchSeqNo == false) {
                    SaveLog(false);
                    LoadData();
                } else {
                    SaveLog(true);
                    LoadData();
                }
            }

        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    string _tag = Func.GetListViewTag(pListView);
        //    switch (_tag) {
        //        case "GetSMSResult":
        //            base.Base_ListViewExport<GetSMSResult>(pListView);
        //            break;
        //        case "GetSMSDtlResult":
        //            base.Base_ListViewExport<GetSMSDtlResult>(pListView);
        //            break;
        //        case "GetSMSMessageLangResult":
        //            base.Base_ListViewExport<GetSMSMessageLangResult>(pListView);
        //            break;

        //    }
        //}


        #endregion

        #region private functions

        private void InitControl() {
            if (LoginInfo.wLineGrp == "") {
                if (base.MenuFunctionCd == ViewModelCode.CRMSMSENQUIRY)
                    _spvm.SearchPanelModel[4].pVisibility = true;
                else
                    _spvm.SearchPanelModel[4].pVisibility = false;
            } else {
                _spvm.SearchPanelModel[4].pVisibility = true;
            }
            _spvm.RefreshLayout();
        }

        private void InitPage() {
            if (base.MenuFunctionCd == ViewModelCode.SMSENQUIRY) {
                __smsType = "normal";
                base.TitleName = Lang.typeSMSENQUIRY_Core;
                TitleName = Lang.typeSMSENQUIRY_Core;
                FunctionCd = ViewModelCode.SMSENQUIRY;
                if (_spvm != null) {
                    _spvm.UcAgentCodeVM.IsShowAgentRemark = false;
                }

            }
            //SMS查詢(CRM)
            else if (base.MenuFunctionCd == ViewModelCode.CRMSMSENQUIRY) {
                __smsType = "crm";
                base.TitleName = Lang.typeCRMSMSENQUIRY_Core;
                TitleName = Lang.typeCRMSMSENQUIRY_Core;
                FunctionCd = ViewModelCode.CRMSMSENQUIRY;
                _spvm.UcList1VM.ItemList = CRMSMSTypeLst.Options;
                if (_spvm != null) {
                    _spvm.UcAgentCodeVM.IsShowAgentRemark = false;
                }
            }
            //SMS查詢(電投)
            else if (base.MenuFunctionCd == ViewModelCode.TELBSMSENQUIRY) {
                __smsType = "telb";
                base.TitleName = Lang.typeTELBSMSENQUIRY_Core;
                TitleName = Lang.typeTELBSMSENQUIRY_Core;
                FunctionCd = ViewModelCode.TELBSMSENQUIRY;
                _spvm.UcList1VM.ItemList = TelbSMSTypeLst.Options;
                if (_spvm != null) {
                    _spvm.UcAgentCodeVM.IsShowAgentRemark = false;
                }
            }
            //SMS查詢(營運)
            else if (base.MenuFunctionCd == ViewModelCode.OPERATESMSENQUIRY) {
                __smsType = "operate";
                base.TitleName = Lang.typeOPERATESMSENQUIRY_Core;
                TitleName = Lang.typeOPERATESMSENQUIRY_Core;
                FunctionCd = ViewModelCode.OPERATESMSENQUIRY;
                _spvm.UcList1VM.ItemList = OperateSMSTypeLst.Options;
            }
            //SMS查詢(海外)
            else if (base.MenuFunctionCd == ViewModelCode.FOREIGNSMSENQUIRY) {
                __smsType = "foreign";
                base.TitleName = Lang.typeFOREIGNSMSENQUIRY_Core;
                TitleName = Lang.typeFOREIGNSMSENQUIRY_Core;
                FunctionCd = ViewModelCode.FOREIGNSMSENQUIRY;
                _spvm.UcList1VM.ItemList = ForeignSMSTypeLst.Options;
            }
            //SMS查詢(e城)
            else if (base.MenuFunctionCd == ViewModelCode.SCMV3SMSENQUIRY) {
                __smsType = "scmv3";
                base.TitleName = Lang.typeSCMV3SMSENQUIRY_Core;
                TitleName = Lang.typeSCMV3SMSENQUIRY_Core;
                FunctionCd = ViewModelCode.SCMV3SMSENQUIRY;
                _spvm.UcList1VM.ItemList = SCMv3TelbSMSTypeLst.Options;
                if (_spvm != null) {
                    _spvm.UcAgentCodeVM.IsShowAgentRemark = false;
                }
            }
            //SMS查詢(MTB)
            else if (base.MenuFunctionCd == ViewModelCode.MTBSMSENQUIRY) {
                __smsType = "mtb";
                base.TitleName = Lang.typeMTBSMSENQUIRY_Core;
                TitleName = Lang.typeMTBSMSENQUIRY_Core;
                FunctionCd = ViewModelCode.MTBSMSENQUIRY;
                _spvm.UcList1VM.ItemList = MTBSMSTypeLst.Options;
                if (_spvm != null) {
                    _spvm.UcAgentCodeVM.IsShowAgentRemark = false;
                }
            }
            //SMS查詢(B數)
            else {
                __smsType = "bplay";
                base.TitleName = Lang.typeBPLAYSMSENQUIRY_Core;
                TitleName = Lang.typeBPLAYSMSENQUIRY_Core;
                FunctionCd = ViewModelCode.BPLAYSMSENQUIRY;
                _spvm.UcList1VM.ItemList = Share.Global.OptionLst.BPlay.BPlaySMSTypeLst.Options;
            }
            //重置搜索類型
            _spvm.UcList1VM.SelectedItem = null;
            IsEnableSMSManual = Check_RoleFunction("SMS_MANUAL", FunctionCd);
            base.Set_ViewModel();
        }

        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
                    }
                    break;
            }
        }

        private void UcAgentCodeVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (_spvm.UcAgentCodeVM.AgentData != null) {
                //if (Convert.ToInt32(_spvm.UcAgentCodeVM.AgentData.wAgentLevel) < 3) {
                //    _spvm.UcAgentCodeVM.AgentData = null;
                //    MessageBox.Show(Lang.txtOnlyAllowShowBelowLevel2);
                //}
            }
        }

        private void InitSearchPanel() {
            _spvm.UcCompanyVM.wCompNo = 0;
            _spvm.UcList2VM.SelectedItem = null;
            _spvm.UcList1VM.SelectedItem = null;
            _spvm.UcAgentCodeVM.Reset();
            _spvm.UcDateTimePeriodVM.wDateShift = "";
            _spvm.UcDateTimePeriodVM.wFmDate = DateTime.UtcNow.AddHours(8).AddDays(-3).Date;
            _spvm.UcDateTimePeriodVM.wToDate = DateTime.UtcNow.AddHours(8).AddDays(1).Date;
            _spvm.wText2 = "";

            //SearchPanelVM.TextBoxKeyDown = new RelayCommand<KeyEventArgs>(EnableRegister_KeyDown);
        }

        private void EnableRegister_KeyDown() {
            if (!string.IsNullOrEmpty(LoginInfo.wAdminAccessCode) && _spvm.wText6 == "#" + LoginInfo.wAdminAccessCode + "#") {
                _spvm.SearchPanelModel[4].pVisibility = true;
                _spvm.RefreshLayout();
            }
        }

        private async void LoadData() {
            IsBusy = true;
            try {
                __searchSeqNo = false;
                int __pxCompNo = 0;
                string __pxCageCodeIn = "";

                if (_spvm.UcCompanyVM.SelectedCompany != null) {
                    __pxCompNo = _spvm.UcCompanyVM.wCompNo;
                    __pxCageCodeIn = _spvm.UcCompanyVM.wCompNo == 0 ? "" : _spvm.UcCompanyVM.wCageCodeIn;
                }
                GetSMSRt _rt = new GetSMSRt() {
                    pTel = (__searchSeqNo == true) ? wSmsNo : _spvm.wText2,
                    pRoomId = _spvm.UcCompanyVM.SelectedCompany == null ? "0" : _spvm.UcCompanyVM.SelectedCompany.wRoomId.ToString(),
                    pYear = wYear,
                    pMonth = wMonth,
                    pSeqNo = (__searchSeqNo == true) ? wSeqNo : 0,
                    pLineGrp = LoginInfo.wLineGrp,
                    pSMSType = __smsType,
                    pType = _spvm.UcList1VM.SelectedItem == null ? "" : _spvm.UcList1VM.SelectedItem.Key,
                    pCompNo = __pxCompNo,
                    bCageCodeIn = __pxCageCodeIn,
                    pAgentCodeIn = _spvm.UcAgentCodeVM.AgentData == null ? "" : _spvm.UcAgentCodeVM.AgentData.wAgentCodeIn,
                    pFromDate = _spvm.UcDateTimePeriodVM.wFmDate,
                    pToDate = _spvm.UcDateTimePeriodVM.wToDate,
                    pMessage = _spvm.wText1,
                    pStatus = _spvm.UcList2VM.SelectedItem == null ? "" : _spvm.UcList2VM.SelectedItem.Key,
                    bPageNum = UcPagerVM.PageNum,
                    bPageSize = UcPagerVM.PageSize,
                    pSource = ""
                };
                wIsVisTel = false;
                GetSMSRp _u = await __repository.GetSMS(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        SMSLst = new ObservableCollection<GetSMSResult>(_u.wLst);
                        UcPagerVM.RecordCount = SMSLst.Select(r => r.wCnt).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        if (SMSLst != null) {
                            SMSLst.Clear();
                        }
                        if (SMSResult != null) {
                            SMSResult = null;
                        }
                        UcPagerVM.RecordCount = 0;
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadSMSDtl() {
            IsDtlBusy = true;
            try {
                if (SMSDtl != null) {
                    SMSDtl.Clear();
                }
                if (SMSResult != null) {

                    GetSMSDtlRt _rt = new GetSMSDtlRt() { pRefRowID = SMSResult.RowID, pSource = SMSResult.wSource };
                    GetSMSDtlRp _u = await __repository.GetSMSDtl(_rt);
                    if (_u.msg == "OK") {
                        if (_u.wRecordCount > 0) {
                            SMSDtl = new ObservableCollection<GetSMSDtlResult>(_u.wLst);
                            //SMSDtlResult = SMSDtl.FirstOrDefault();
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                    }
                }
            } finally {
                IsDtlBusy = false;
            }
        }

        private async void LoadSMSDtlMsg() {
            IsMsgBusy = true;
            try {
                if (SMSMsgLst != null) {
                    SMSMsgLst.Clear();
                }
                if (SMSResult != null) {
                    GetSMSMessageLangRt _rt = new GetSMSMessageLangRt() { pRefRowID = SMSResult.RowID, pSource = SMSResult.wSource };
                    GetSMSMessageLangRp _u = await __repository.GetSMSMessageLang(_rt);
                    if (_u.msg == "OK") {
                        if (_u.wRecordCount > 0) {
                            SMSMsgLst = new ObservableCollection<GetSMSMessageLangResult>(_u.wLst);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                    }
                }
            } finally {
                IsMsgBusy = false;
            }
        }

        private void OnSearchSMSData() {
            InitSearchPanel();
            __searchSeqNo = true;
            __actionType = "SearchSMS";
            Check_ActionCodeProcess("SEARCH", new ModelBase() { });
        }

        private async void SaveLog(bool flag = false) {
            WriteUserEnquiryLogRt _rt = new WriteUserEnquiryLogRt();
            if (!flag) {
                string _selAgentCodeIn;
                // save log              
                __actionDesc = "";
                __actionDesc += " " + Lang.global_txtComp + ":" + _spvm.UcCompanyVM.SelectedCompany.wCName;
                _selAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn ?? "";
                if (_spvm.UcList1VM.SelectedItem != null) {
                    __actionDesc += " +" + Lang.global_txtSearchType + ":" + _spvm.UcList1VM.SelectedItem.Title;
                }
                if (_spvm.UcDateTimePeriodVM.wFmDate != null) {
                    __actionDesc += " +" + Lang.txtDateRange + ":" + ((DateTime)_spvm.UcDateTimePeriodVM.wFmDate).ToString(ConstantString.STR_DATETIME);
                }
                if (_spvm.UcDateTimePeriodVM.wToDate != null) {
                    __actionDesc += Lang.txtDateTo + " " + ((DateTime)_spvm.UcDateTimePeriodVM.wToDate).ToString(ConstantString.STR_DATETIME);
                }

                if (_spvm.UcList2VM.SelectedItem != null) {
                    __actionDesc += " +" + Lang.wStatus + ":" + _spvm.UcList2VM.SelectedItem.Title;
                }
                _rt.pAgentCodeIn = _selAgentCodeIn;
                __actionDesc = __actionDesc == "" ? "" : Lang.txtButton + ":" + Lang.global_btnSearch + " " + Lang.txtOption + __actionDesc;
            } else {
                __actionDesc = "";
                if (wSmsNo.Trim() != "")
                    __actionDesc += ((__actionDesc == "") ? "" : " +") + Lang.txtExtraNumber + ":" + wSmsNo.Trim();

                if (wSeqNo != 0)
                    __actionDesc += ((__actionDesc == "") ? "" : " +") + Lang.txtNumber + ":" + Convert.ToString(wSeqNo);
                if (_spvm.UcCompanyVM.SelectedCompany != null) {
                    if (_spvm.UcCompanyVM.SelectedCompany.wRoomId != null)
                        __actionDesc += ((__actionDesc == "") ? "" : " +") + Lang.wLocation + ":" + _spvm.UcCompanyVM.SelectedCompany.wCName;
                }
                __actionDesc += ((__actionDesc == "") ? "" : " +") + Lang.wMontly + ":" + Convert.ToString(wYear) + Lang.wYear + Convert.ToString(wMonth) + Lang.wMonth;

                __actionDesc = __actionDesc == "" ? "" : Lang.txtButton + ":" + Lang.btnSearchSMSSeqNo + " " + Lang.txtOption + __actionDesc;
            }
            _rt.pRecordType = "AGENT";
            _rt.pComputerName = LoginInfo.wMachineName;
            _rt.pMacAddress = "";
            _rt.pAgentCodeIn = _rt.pAgentCodeIn ?? "";
            _rt.pPage = FunctionCd;
            _rt.pPageName = Lang.ResourceManager.GetString("type" + FunctionCd + "_Core");
            _rt.pAction = "Read";
            _rt.pImgType = "";
            _rt.pCompNo = LoginInfo.wCompNo;
            _rt.pUserRID = base.UpdateUserRid ?? 0;
            _rt.pActionDesc = __actionDesc;
            string _u = await __repository.WriteUserEnquiryLog(_rt);
            if (_u != "OK") {
                ShowMessage(DialogType.Information, Lang.global_MsgErrForWriteUserEnquiryLog + "\n" + _u);
            }
        }

        private async void OnResendSMS(GetSMSDtlResult pData) {
            if (pData != null) {
                if (pData is GetSMSDtlResult) {
                    GetSMSDtlResult obj = pData.CastWithPropertyNames<GetSMSDtlResult>();                    
                    obj.wSendDateTime = DateTime.UtcNow.AddHours(8);

                    SetSMSDtlRt _rt = new SetSMSDtlRt() {
                        pData = obj,
                        pResend = "Y",
                        bMainCompNo = LoginInfo.wCompMainNo
                    };

                    if (obj.wSource == "RollsMary") {                        

                        GetSMSDtlByIdRp _u = await __repository.SetSMSDtl(_rt);
                        if (_u.wRecordCount > 0) {
                            _u.wLst.ToList().ForEach(e => SMSDtl.Add(e.CastWithPropertyNames<GetSMSDtlResult>()));
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _u.msg);
                        }
                    } else {                     

                        GetSMSDtlByIdRp _u = await __repository.SUNERP_SetSMSDtl(_rt);
                        if (_u.wRecordCount > 0) {
                            _u.wLst_Sunerp.ToList().ForEach(e => SMSDtl.Add(e.CastWithPropertyNames<GetSMSDtlResult>()));
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _u.msg);
                        }
                    }
                   
                }
            }
        }


        private void OnSendSMS() {
            //CreatePopup(typeof(PopupSMSPreviewView), SMSTemplateType.SMS_MANUAL.ToString(), new ModelBase() { });
            Check_ActionCodeProcess("SMS_MANUAL", new ModelBase() { }, this.FunctionCd);
        }

        private void OnShowTel() {
            if (SMSDtl != null) {

                string _tmpSearchStr = SearchStr;
                if (SMSDtl.Where(q => !string.IsNullOrEmpty(q.wAgentCodeIn)).Count() > 0) {
                    __PageAgentCodeIn = SMSDtl.Where(q => !string.IsNullOrEmpty(q.wAgentCodeIn)).FirstOrDefault().wAgentCodeIn;
                }

                if (SMSTypeLst.Options.Where(q => q.Key == SMSResult.wType).Count() > 0) {
                    SearchStr = string.Concat(SMSTypeLst.Options.Where(q => q.Key == SMSResult.wType).First().Title, " | ", ((DateTime)SMSResult.wCurDateTime).ToString(ConstantString.STR_DATETIME_LONG));
                } else {
                    SearchStr = string.Concat(SMSResult.wType, " | ", ((DateTime)SMSResult.wCurDateTime).ToString(ConstantString.STR_DATETIME_LONG));
                }

                Check_ActionCodeProcess("SEARCH_TEL", new ModelBase() { }, "SMSENQUIRY");
                SearchStr = _tmpSearchStr;
                __PageAgentCodeIn = null;
            }
        }
        #endregion
    }
}
