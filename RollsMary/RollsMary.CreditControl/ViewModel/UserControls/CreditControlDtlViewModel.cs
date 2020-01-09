using DevExpress.Xpf.Grid;
using GalaSoft.MvvmLight.Command;
using Microsoft.Win32;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.View.Popup;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.CreditControl.CreditControlService;
using RollsMary.CreditControl.Model;
using RollsMary.CreditControl.Popup.View;
using RollsMary.CreditControl.Service;
using RollsMary.CreditControl.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.IO;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Input;


namespace RollsMary.CreditControl.ViewModel.UserControls {
    public class CreditControlDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            __ucPhotoVM.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CreditControlDtlViewModel>(TypeKey);
        }

        private CreditControlRepository _repository = new CreditControlRepository();
        public RelayCommand<object> ShowDtl_Command { get; private set; }
        public RelayCommand NextAgentPhotoCommand { get; private set; }
        public RelayCommand PreAgentPhotoCommand { get; private set; }
        public RelayCommand<object> SearchTypeCommandV2 { get; private set; }
        private int __curAgentPhotoIndex = 0;
        private Amount10kConvertor __converter_10K = new Amount10kConvertor();
        private string _SelectedAgentCodeIn = string.Empty;


        public CreditControlDtlViewModel() {
            ShowDtl_Command = new RelayCommand<object>((param) => Check_Detail(param as string));
            NextAgentPhotoCommand = new RelayCommand(OnNextAgentPhotoCommand);
            PreAgentPhotoCommand = new RelayCommand(OnPreAgentPhotoCommand);
            SearchTypeCommandV2 = new RelayCommand<object>((param) => OnSearchTypeCommand(param as string));
        }


        //public override void Set_ViewModel() {
        //    //Set ViewModel Setting
        //    //FunctionCd = ViewModelCode.UC_CREDITCONTROLDTL;
        //    //ModuleTitle = "Uc CreditControlDtl";

        //    base.Set_ViewModel();
        //}

        #region UC Control
        private UcPhotoViewModel __ucAgentPhotoVM;
        public UcPhotoViewModel UcAgentPhotoVM {
            get {
                if (__ucAgentPhotoVM == null) {
                    __ucAgentPhotoVM = new UcPhotoViewModel(Lang.txtUploadPhoto, FileCategory.AGENT.ToString(), "mAgent", null, FileType.PHOTO.ToString(), false);
                    __ucAgentPhotoVM.borderThickness = 0;
                    __ucAgentPhotoVM.IsShowDefaultPhoto = true;
                }
                return __ucAgentPhotoVM;
            }
        }


        private UcPhotoViewModel __ucAgentIDVM;
        public UcPhotoViewModel UcAgentIDVM {
            get {
                if (__ucAgentIDVM == null) {
                    __ucAgentIDVM = new UcPhotoViewModel(Lang.txtUploadID, FileCategory.AGENT.ToString(), "mAgent", null, FileType.ID.ToString(), false);
                    __ucAgentIDVM.borderThickness = 0;
                    __ucAgentIDVM.IsShowDefaultPhoto = true;
                }
                return __ucAgentIDVM;
            }
        }


        private UcPhotoViewModel __ucAgentPassportVM;
        public UcPhotoViewModel UcAgentPassportVM {
            get {
                if (__ucAgentPassportVM == null) {
                    __ucAgentPassportVM = new UcPhotoViewModel(Lang.txtUploadPassport, FileCategory.AGENT.ToString(), "mAgent", null, FileType.PASSPORT.ToString(), false);
                    __ucAgentPassportVM.borderThickness = 0;
                    __ucAgentPassportVM.IsShowDefaultPhoto = true;
                }
                return __ucAgentPassportVM;
            }
        }


        private UcPhotoViewModel __ucAgentApplicationVM;
        public UcPhotoViewModel UcAgentApplicationVM {
            get {
                if (__ucAgentApplicationVM == null) {
                    __ucAgentApplicationVM = new UcPhotoViewModel(Lang.txtUploadAppForm, FileCategory.AGENT.ToString(), "mAgent", null, FileType.APPLICATION.ToString(), false);
                    __ucAgentApplicationVM.borderThickness = 0;
                    __ucAgentApplicationVM.IsShowDefaultPhoto = true;
                }
                return __ucAgentApplicationVM;
            }
        }


        private UcPhotoViewModel __ucAgentSignatureVM;
        public UcPhotoViewModel UcAgentSignatureVM {
            get {
                if (__ucAgentSignatureVM == null) {
                    __ucAgentSignatureVM = new UcPhotoViewModel(Lang.txtUploadSignature, FileCategory.AGENT.ToString(), "mAgent", null, FileType.SIGNATURE.ToString(), false);
                    __ucAgentSignatureVM.borderThickness = 0;
                    __ucAgentSignatureVM.IsShowDefaultPhoto = true;
                }
                return __ucAgentSignatureVM;
            }
        }


        private UcPhotoViewModel __ucPhotoVM;
        public UcPhotoViewModel UcPhotoVM {
            get {
                return __ucPhotoVM;
            }
            set {
                Set(() => UcPhotoVM, ref __ucPhotoVM, value);
            }
        }


        private List<UcPhotoViewModel> __ucPhotoVMLst;
        public List<UcPhotoViewModel> UcPhotoVMLst {
            get {
                if (__ucPhotoVMLst == null) {
                    __ucPhotoVMLst = new List<UcPhotoViewModel>();
                    __ucPhotoVMLst.Add(UcAgentIDVM);
                    __ucPhotoVMLst.Add(UcAgentPassportVM);
                    __ucPhotoVMLst.Add(UcAgentPhotoVM);
                    __ucPhotoVMLst.Add(UcAgentApplicationVM);
                    __ucPhotoVMLst.Add(UcAgentSignatureVM);
                }
                return __ucPhotoVMLst;
            }
        }


        private UcDateViewModel __UcDateVM;
        public UcDateViewModel UcDateVM {
            get {
                if (__UcDateVM == null) {
                    __UcDateVM = new UcDateViewModel();
                    __UcDateVM.IsShowDate = false;
                    __UcDateVM.IsShowYear = false;
                    __UcDateVM.IsShowYearMth = true;
                    __UcDateVM.wDate = LoginInfo.wInputDate;
                    __UcDateVM.wYearMth = LoginInfo.wYearMth;
                }
                return __UcDateVM;
            }
        }


        private UcDateViewModel __UcDateRollingYearMthVM;
        public UcDateViewModel UcDateRollingYearMthVM {
            get {
                if (__UcDateRollingYearMthVM == null) {
                    __UcDateRollingYearMthVM = new UcDateViewModel();
                    __UcDateRollingYearMthVM.IsShowDate = false;
                    __UcDateRollingYearMthVM.IsShowYear = false;
                    __UcDateRollingYearMthVM.IsShowYearMth = true;
                    __UcDateRollingYearMthVM.wDate = LoginInfo.wInputDate;
                    __UcDateRollingYearMthVM.wYearMth = LoginInfo.wYearMth;
                }
                return __UcDateRollingYearMthVM;
            }
        }


        private UcCompanyViewModel __UcCompAllStatusVM;
        public UcCompanyViewModel UcCompAllStatusVM {
            get {
                if (__UcCompAllStatusVM == null) {
                    __UcCompAllStatusVM = new UcCompanyViewModel {
                        IsShowAllCurrency = true,
                        IsShowCurrCode = true,
                        IsShowAllLocation = false,
                        IsShowComp = false,
                        IsShowCage = false,
                        IsShowDropDownComp = false,
                        wLocationText = Lang.txtArea,
                        wCompNo = 0,
                        wCageCodeIn = ""
                    };
                }
                return __UcCompAllStatusVM;
            }
        }


        private UcDateViewModel __UcDateReturnYearVM;
        public UcDateViewModel UcDateReturnYearVM {
            get {
                if (__UcDateReturnYearVM == null) {
                    __UcDateReturnYearVM = new UcDateViewModel();
                    __UcDateReturnYearVM.IsShowDate = false;
                    __UcDateReturnYearVM.IsShowYear = true;
                    __UcDateReturnYearVM.IsShowYearMth = false;
                    __UcDateReturnYearVM.wDate = LoginInfo.wInputDate;
                    __UcDateReturnYearVM.wYear = DateTime.Now.Year.ToString();
                }
                return __UcDateReturnYearVM;
            }
        }


        private UcDateViewModel __UcDateMarkerAnalysisYearVM;
        public UcDateViewModel UcDateMarkerAnalysisYearVM {
            get {
                if (__UcDateMarkerAnalysisYearVM == null) {
                    __UcDateMarkerAnalysisYearVM = new UcDateViewModel();
                    __UcDateMarkerAnalysisYearVM.IsShowDate = false;
                    __UcDateMarkerAnalysisYearVM.IsShowYear = true;
                    __UcDateMarkerAnalysisYearVM.IsShowYearMth = false;
                    __UcDateMarkerAnalysisYearVM.wDate = LoginInfo.wInputDate;
                    __UcDateMarkerAnalysisYearVM.wYear = DateTime.Now.Year.ToString();
                }
                return __UcDateMarkerAnalysisYearVM;
            }
        }


        private UcDateViewModel __UcDateReturnYearMthVM;
        public UcDateViewModel UcDateReturnYearMthVM {
            get {
                if (__UcDateReturnYearMthVM == null) {
                    __UcDateReturnYearMthVM = new UcDateViewModel();
                    __UcDateReturnYearMthVM.IsShowDate = false;
                    __UcDateReturnYearMthVM.IsShowYear = false;
                    __UcDateReturnYearMthVM.IsShowYearMth = true;
                    __UcDateReturnYearMthVM.wDate = LoginInfo.wInputDate;
                    __UcDateReturnYearMthVM.wYearMth = LoginInfo.wYearMth;
                }
                return __UcDateReturnYearMthVM;
            }
        }


        private UcPagerViewModel _LastWinLoss_UcPagerVM;
        public UcPagerViewModel LastWinLoss_UcPagerVM {
            get {
                if (_LastWinLoss_UcPagerVM == null) {
                    _LastWinLoss_UcPagerVM = new UcPagerViewModel();
                    _LastWinLoss_UcPagerVM.PropertyChanged += _LastWinLoss_UcPagerVM_PropertyChanged;
                }
                return _LastWinLoss_UcPagerVM;
            }
        }


        private UcPagerViewModel _AllIOUTrace_UcPagerVM;
        public UcPagerViewModel AllIOUTrace_UcPagerVM {
            get {
                if (_AllIOUTrace_UcPagerVM == null) {
                    _AllIOUTrace_UcPagerVM = new UcPagerViewModel();
                    _AllIOUTrace_UcPagerVM.PropertyChanged += _AllIOUTrace_UcPagerVM_PropertyChanged;
                }
                return _AllIOUTrace_UcPagerVM;
            }
        }

        private CreditTabItemViewModel __UcCreditTabItemVM;
        public CreditTabItemViewModel UcCreditTabItemVM {
            get {
                if (__UcCreditTabItemVM == null) {
                    __UcCreditTabItemVM = new CreditTabItemViewModel();
                    __UcCreditTabItemVM.PropertyChanged += _UcCreditTabItemVM_PropertyChanged;
                }
                return __UcCreditTabItemVM;
            }
        }

        private CreditTabItemViewModel __UcCreditTabItemVM_Marker;
        public CreditTabItemViewModel UcCreditTabItemVM_Marker {
            get {
                if (__UcCreditTabItemVM_Marker == null) {
                    __UcCreditTabItemVM_Marker = new CreditTabItemViewModel();
                    //__UcCreditTabItemVM_Marker.PropertyChanged += _UcCreditTabItemVM_PropertyChanged;
                }
                return __UcCreditTabItemVM_Marker;
            }
        }

        private CreditTabItemViewModel __UcCreditTabItemVM_MarkerC;
        public CreditTabItemViewModel UcCreditTabItemVM_MarkerC {
            get {
                if (__UcCreditTabItemVM_MarkerC == null) {
                    __UcCreditTabItemVM_MarkerC = new CreditTabItemViewModel();
                    __UcCreditTabItemVM_MarkerC.PropertyChanged += _UcCreditTabItemVM_PropertyChanged;
                }
                return __UcCreditTabItemVM_MarkerC;
            }
        }

        private CreditTabItemViewModel __UcCreditTabItemVM_MarkerM;
        public CreditTabItemViewModel UcCreditTabItemVM_MarkerM {
            get {
                if (__UcCreditTabItemVM_MarkerM == null) {
                    __UcCreditTabItemVM_MarkerM = new CreditTabItemViewModel();
                    //__UcCreditTabItemVM_Marker.PropertyChanged += _UcCreditTabItemVM_PropertyChanged;
                }
                return __UcCreditTabItemVM_MarkerM;
            }
        }

        private CreditTabItemViewModel __UcCreditTabItemVM_MarkerT;
        public CreditTabItemViewModel UcCreditTabItemVM_MarkerT {
            get {
                if (__UcCreditTabItemVM_MarkerT == null) {
                    __UcCreditTabItemVM_MarkerT = new CreditTabItemViewModel();
                }
                return __UcCreditTabItemVM_MarkerT;
            }
        }

        #endregion UC Control

        #region Binding
        private bool __doScrollToTop;
        public bool DoScrollToTop {
            get { return __doScrollToTop; }
            set {
                Set(() => DoScrollToTop, ref __doScrollToTop, !__doScrollToTop);
            }
        }

        private bool __IsPersonalStatusBusy = false;
        public bool IsPersonalStatusBusy {
            get { return __IsPersonalStatusBusy; }
            set { Set(() => IsPersonalStatusBusy, ref __IsPersonalStatusBusy, value); }
        }

        private bool __IsCreditStatusBusy = false;
        public bool IsCreditStatusBusy {
            get { return __IsCreditStatusBusy; }
            set { Set(() => IsCreditStatusBusy, ref __IsCreditStatusBusy, value); }
        }

        private bool __IsCreditDocBusy = false;
        public bool IsCreditDocBusy {
            get { return __IsCreditDocBusy; }
            set { Set(() => IsCreditDocBusy, ref __IsCreditDocBusy, value); }
        }

        private bool __IsCreditAppointmentBusy = false;
        public bool IsCreditAppointmentBusy {
            get { return __IsCreditAppointmentBusy; }
            set { Set(() => IsCreditAppointmentBusy, ref __IsCreditAppointmentBusy, value); }
        }

        private bool __IsRollingStatusBusy = false;
        public bool IsRollingStatusBusy {
            get { return __IsRollingStatusBusy; }
            set { Set(() => IsRollingStatusBusy, ref __IsRollingStatusBusy, value); }
        }


        private bool __IsContactStatusBusy = false;
        public bool IsContactStatusBusy {
            get { return __IsContactStatusBusy; }
            set { Set(() => IsContactStatusBusy, ref __IsContactStatusBusy, value); }
        }


        private bool __IsDataAnalysisStatusBusy = false;
        public bool IsDataAnalysisStatusBusy {
            get { return __IsDataAnalysisStatusBusy; }
            set { Set(() => IsDataAnalysisStatusBusy, ref __IsDataAnalysisStatusBusy, value); }
        }


        private bool __selectedIOUTraceIncl_IOU = true;
        public bool SelectedIOUTraceIncl_IOU {
            get {
                bool _rtn = __selectedIOUTraceIncl_IOU;
                return _rtn;
            }
            set { Set(() => SelectedIOUTraceIncl_IOU, ref __selectedIOUTraceIncl_IOU, value); }
        }


        private bool __selectedIOUTraceIncl_CashIOU = true;
        public bool SelectedIOUTraceIncl_CashIOU {
            get {
                bool _rtn = __selectedIOUTraceIncl_CashIOU;

                return _rtn;
            }
            set { Set(() => SelectedIOUTraceIncl_CashIOU, ref __selectedIOUTraceIncl_CashIOU, value); }
        }


        private bool __selectedIOUTraceIncl_Operate = true;
        public bool SelectedIOUTraceIncl_Operate {
            get {
                bool _rtn = __selectedIOUTraceIncl_Operate;
                return _rtn;
            }
            set { Set(() => SelectedIOUTraceIncl_Operate, ref __selectedIOUTraceIncl_Operate, value); }
        }


        private bool __selectedIOUTraceIncl_Foreign = true;
        public bool SelectedIOUTraceIncl_Foreign {
            get {
                bool _rtn = __selectedIOUTraceIncl_Foreign;
                return _rtn;
            }
            set { Set(() => SelectedIOUTraceIncl_Foreign, ref __selectedIOUTraceIncl_Foreign, value); }
        }


        private string __custWinLossPeriodType = "";
        public string CustWinLossPeriodType { get { return __custWinLossPeriodType; } set { __custWinLossPeriodType = value; /*Load_CustWinLossTran();*/ _LastWinLoss_UcPagerVM.PageNum = 1; } }


        private string __custWinLossChipType = "";
        public string CustWinLossChipType { get { return __custWinLossChipType; } set { __custWinLossChipType = value; /*Load_CustWinLossTran();*/ _LastWinLoss_UcPagerVM.PageNum = 1; } }


        private string __custWinLossPlayType = "";
        public string CustWinLossPlayType { get { return __custWinLossPlayType; } set { __custWinLossPlayType = value; /*Load_CustWinLossTran();*/ _LastWinLoss_UcPagerVM.PageNum = 1; } }


        private string __wTotalWinLoss;
        public string wTotalWinLoss { get { return __wTotalWinLoss; } set { Set(() => wTotalWinLoss, ref __wTotalWinLoss, value); } }


        public string __MarkerTabHeader = string.Format("{0}{1}{2}{3}{4}", LoginInfo.wYearMth.Substring(0, 4), Lang.txtCutoff, LoginInfo.wYearMth.Substring(4, 2), Lang.wMontly + Lang.txtMarkerReturnTypeC, 0);
        public string MarkerTabHeader { get { return __MarkerTabHeader; } set { Set(() => MarkerTabHeader, ref __MarkerTabHeader, string.Format("{0}{1}{2}{3}{4}", LoginInfo.wYearMth.Substring(0, 4), Lang.txtCutoff, LoginInfo.wYearMth.Substring(4, 2), Lang.wMontly + Lang.txtMarkerReturnTypeC, value)); } }


        public string _MarkerReturnTypeC = Lang.global_msgNoRecord;
        public string MarkerReturnTypeC { get { return _MarkerReturnTypeC; } set { Set(() => MarkerReturnTypeC, ref _MarkerReturnTypeC, value); } }


        public string _MarkerAnalysisType = Lang.global_msgNoRecord;
        public string MarkerAnalysisType { get { return _MarkerAnalysisType; } set { Set(() => MarkerAnalysisType, ref _MarkerAnalysisType, value); } }


        private DateTime? __wSolutionExpDate = null;
        public DateTime? wSolutionExpDate {
            get { return __wSolutionExpDate; }
            set {
                Set(() => wSolutionExpDate, ref __wSolutionExpDate, value);
                if (wSolutionExpDate == null) {
                    IsEnabled_wSolutionExtDay = false;
                } else {
                    IsEnabled_wSolutionExtDay = true;
                }
            }
        }

        private string _ReturnMarkerInfoString = string.Empty;
        public string ReturnMarkerInfoString { get { return _ReturnMarkerInfoString; } set { Set(() => ReturnMarkerInfoString, ref _ReturnMarkerInfoString, value); } }

        private string _ReturnMarkerInfoAgentCreateDate = string.Empty;
        public string ReturnMarkerInfoAgentCreateDate { get { return _ReturnMarkerInfoAgentCreateDate; } set { Set(() => ReturnMarkerInfoAgentCreateDate, ref _ReturnMarkerInfoAgentCreateDate, value); } }




        private bool __IsEnabled_wSolutionExpDate = true;
        public bool IsEnabled_wSolutionExpDate { get { return __IsEnabled_wSolutionExpDate; } set { Set(() => IsEnabled_wSolutionExpDate, ref __IsEnabled_wSolutionExpDate, value); } }


        private bool __IsEnabled_wSolutionExtDay = false;
        public bool IsEnabled_wSolutionExtDay { get { return __IsEnabled_wSolutionExtDay; } set { Set(() => IsEnabled_wSolutionExtDay, ref __IsEnabled_wSolutionExtDay, value); } }


        private Visibility _VisMarkerReturnChart = Visibility.Collapsed;
        public Visibility VisMarkerReturnChart { get { return _VisMarkerReturnChart; } set { Set(() => VisMarkerReturnChart, ref _VisMarkerReturnChart, value); } }



        private bool __IsShowPersionalStatus = false;
        public bool IsShowPersionalStatus { get { return __IsShowPersionalStatus; } set { Set(() => IsShowPersionalStatus, ref __IsShowPersionalStatus, value); } }


        private bool __IsShowCreditStatus = false;
        public bool IsShowCreditStatus { get { return __IsShowCreditStatus; } set { Set(() => IsShowCreditStatus, ref __IsShowCreditStatus, value); } }

        private bool __IsShowReturnRecords = false;
        public bool IsShowReturnRecords { get { return __IsShowReturnRecords; } set { Set(() => IsShowReturnRecords, ref __IsShowReturnRecords, value); } }


        private bool __IsShowRollingStatus = false;
        public bool IsShowRollingStatus { get { return __IsShowRollingStatus; } set { Set(() => IsShowRollingStatus, ref __IsShowRollingStatus, value); } }


        private bool __IsContactStatus = false;
        public bool IsContactStatus { get { return __IsContactStatus; } set { Set(() => IsContactStatus, ref __IsContactStatus, value); } }


        private bool __IsDataAnalysisStatus = false;
        public bool IsDataAnalysisStatus { get { return __IsDataAnalysisStatus; } set { Set(() => IsDataAnalysisStatus, ref __IsDataAnalysisStatus, value); } }


        private string __MarkerReturnItem = "ALL";
        public string MarkerReturnItem {
            get { return __MarkerReturnItem; }
            set {
                Set(() => MarkerReturnItem, ref __MarkerReturnItem, value);
            }
        }

        private string __MarkerReturnDtlItem = "ALL";
        public string MarkerReturnDtlItem {
            get { return __MarkerReturnDtlItem; }
            set {
                Set(() => MarkerReturnDtlItem, ref __MarkerReturnDtlItem, value);
            }
        }

        private string __creditControlPeriodType = "";
        public string CreditControlPeriodType { get { return __creditControlPeriodType; } set { __creditControlPeriodType = value; /*Load_AgentSummary_ALLIOUTrace();*/ _AllIOUTrace_UcPagerVM.PageNum = 1; } }


        private GetCreditControlContact_ByAgentCodeInResult __ContactDtlResult;
        public GetCreditControlContact_ByAgentCodeInResult ContactDtlResult {
            get { return __ContactDtlResult; }
            set {
                Set(() => ContactDtlResult, ref __ContactDtlResult, value);
                if (ContactDtlResult != null) {
                    ContactDtlResult.PropertyChanged -= ContactResult_PropertyChanged;
                    ContactDtlResult.PropertyChanged += ContactResult_PropertyChanged;
                    if (ContactDtlResult.wSolutionExtDay == 0) {
                        IsEnabled_wSolutionExpDate = true;
                    } else {
                        IsEnabled_wSolutionExpDate = false;
                    }
                }
            }
        }

        private GetCreditControlAppointmentResult __ContactAppointmentResult;
        public GetCreditControlAppointmentResult ContactAppointmentResult {
            get { return __ContactAppointmentResult; }
            set {
                Set(() => ContactAppointmentResult, ref __ContactAppointmentResult, value);
                //if (ContactDtlResult != null) {
                //    ContactDtlResult.PropertyChanged -= ContactResult_PropertyChanged;
                //    ContactDtlResult.PropertyChanged += ContactResult_PropertyChanged;
                //}
            }
        }

        private string __AllIOUTraceStatusItem = "ALL";
        public string AllIOUTraceStatusItem {
            get { return __AllIOUTraceStatusItem; }
            set {
                Set(() => AllIOUTraceStatusItem, ref __AllIOUTraceStatusItem, value);

                SelectedIOUTraceIncl_IOU =
                SelectedIOUTraceIncl_CashIOU =
                SelectedIOUTraceIncl_Operate =
                SelectedIOUTraceIncl_Foreign = false;

                switch (value) {
                    case "ALL":
                        SelectedIOUTraceIncl_IOU =
                        SelectedIOUTraceIncl_CashIOU =
                        SelectedIOUTraceIncl_Operate =
                        SelectedIOUTraceIncl_Foreign = true;
                        break;

                    case "IOU":
                        SelectedIOUTraceIncl_IOU =
                        SelectedIOUTraceIncl_CashIOU = true;
                        break;

                    case "Y":
                        SelectedIOUTraceIncl_IOU =
                        SelectedIOUTraceIncl_CashIOU =
                        SelectedIOUTraceIncl_Operate = true;
                        break;

                    case "F":
                        SelectedIOUTraceIncl_IOU =
                        SelectedIOUTraceIncl_CashIOU =
                        SelectedIOUTraceIncl_Foreign = true;
                        break;
                }
                //Load_AgentSummary_ALLIOUTrace();
                _AllIOUTrace_UcPagerVM.PageNum = 1;
            }
        }

        private bool __IsShowRollingWholeLine = false;
        public bool IsShowRollingWholeLine {
            get { return __IsShowRollingWholeLine; }
            set { Set(() => IsShowRollingWholeLine, ref __IsShowRollingWholeLine, value); }
        }

        private bool __IsShowOnly = true;
        public bool IsShowOnly {
            get { return __IsShowOnly; }
            set {
                Set(() => IsShowOnly, ref __IsShowOnly, value);
                Load_CustWinLossTran();
            }
        }

        private bool __IsTotal = false;
        public bool IsTotal {
            get { return __IsTotal; }
            set {
                Set(() => IsTotal, ref __IsTotal, value);
            }
        }

        private char __IsBadDebtOnly = 'N';
        public char IsBadDebtOnly {
            get { return __IsBadDebtOnly; }
            set {
                Set(() => IsBadDebtOnly, ref __IsBadDebtOnly, value);
            }
        }

        //<!--信貸額概況 CreditStatus--> For Popup
        private GetCreditControlAgent_UpLvlResult __Credit_Summary = new GetCreditControlAgent_UpLvlResult();
        public GetCreditControlAgent_UpLvlResult Credit_Summary { get { return __Credit_Summary; } set { Set(() => Credit_Summary, ref __Credit_Summary, value); } }

        private DateTime? __oldAppointmentDate = null;
        public DateTime? OldAppointmentDate {
            get { return __oldAppointmentDate; }
            set {
                Set(() => OldAppointmentDate, ref __oldAppointmentDate, value);
            }
        }


        private int __oldAppointmentDay = 0;
        public int OldAppointmentDay {
            get { return __oldAppointmentDay; }
            set {
                Set(() => OldAppointmentDay, ref __oldAppointmentDay, value);
            }
        }


        private string __oldAppointmentStatus = string.Empty;
        public string OldAppointmentStatus {
            get { return __oldAppointmentStatus; }
            set {
                Set(() => OldAppointmentStatus, ref __oldAppointmentStatus, value);
            }
        }
        private UcDateViewModel __UcTopDateVM;

        public UcDateViewModel UcTopDateVM {
            get {
                if (__UcTopDateVM == null) {
                    __UcTopDateVM = new UcDateViewModel();
                    __UcTopDateVM.IsShowDate = false;
                    __UcTopDateVM.IsShowYear = false;
                    __UcTopDateVM.IsShowYearMth = true;
                    if (!String.IsNullOrWhiteSpace(LoginInfo.wPeriodCodeIn)) {
                        var array = LoginInfo.wPeriodCodeIn.Split('_');
                        if (array.Length > 1) {
                            __UcTopDateVM.wYearMth = array[1];
                        }
                    } else {
                        __UcTopDateVM.wYearMth = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATE_YEARMTH);
                    }
                    __UcTopDateVM.PropertyChanged += __UcTopDateVM_PropertyChanged;
                }
                return __UcTopDateVM;
            }
        }

        private void __UcTopDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wYear":
                case "wMonth":
                    Preload();
                    break;

                default:
                    break;
            }
        }

        private UcPagerViewModel _UcPagerVM_Appointment;
        public UcPagerViewModel UcPagerVM_Appointment {
            get {
                if (_UcPagerVM_Appointment == null) {
                    _UcPagerVM_Appointment = new UcPagerViewModel();
                    _UcPagerVM_Appointment.PageSize = 10;
                    _UcPagerVM_Appointment.PropertyChanged += _UcPagerVM_Appointment_PropertyChanged;
                }
                return _UcPagerVM_Appointment;
            }
        }

        private void _UcPagerVM_Appointment_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    Load_CreditControlAppointment(CreditControlAgent.wAgentCodeIn);
                    break;
            }
        }

        private UcPagerViewModel _UcPagerVM_Doc;
        public UcPagerViewModel UcPagerVM_Doc {
            get {
                if (_UcPagerVM_Doc == null) {
                    _UcPagerVM_Doc = new UcPagerViewModel();
                    _UcPagerVM_Doc.PageSize = 5;
                    _UcPagerVM_Doc.PropertyChanged += _UcPagerVM_Doc_PropertyChanged;
                }
                return _UcPagerVM_Doc;
            }
        }

        private void _UcPagerVM_Doc_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    Load_Document(CreditControlAgent.wAgentCodeIn);
                    break;
            }
        }
        private List<AgentFollowListItem> __AgentFollowVMList = new List<AgentFollowListItem>();
        public List<AgentFollowListItem> AgentFollowVMList {
            get { return __AgentFollowVMList; }
            set {
                Set(() => AgentFollowVMList, ref __AgentFollowVMList, value);
            }
        }

        private string __CreditControlAgentFollower = "";
        public string CreditControlAgentFollower {
            get { return __CreditControlAgentFollower; }
            set {
                Set(() => CreditControlAgentFollower, ref __CreditControlAgentFollower, value);
            }
        }


        private List<GetAgentFollowResult> __AgentFollowList = new List<GetAgentFollowResult>();
        public List<GetAgentFollowResult> AgentFollowList {
            get { return __AgentFollowList; }
            set {
                Set(() => AgentFollowList, ref __AgentFollowList, value);
            }
        }

        private List<GetAgentFollowDtl_ByAgentCodeInResult> __AgentFollowDtlList = new List<GetAgentFollowDtl_ByAgentCodeInResult>();
        public List<GetAgentFollowDtl_ByAgentCodeInResult> AgentFollowDtlList {
            get { return __AgentFollowDtlList; }
            set {
                Set(() => AgentFollowDtlList, ref __AgentFollowDtlList, value);
            }
        }
        #endregion Binding

        #region Label
        private UcAgentLabelViewModel __UcAgentLabelVM;
        public UcAgentLabelViewModel UcAgentLabelVM {
            get {
                if (__UcAgentLabelVM == null) {
                    __UcAgentLabelVM = new UcAgentLabelViewModel();
                }
                return __UcAgentLabelVM;
            }
        }

        // 不達標
        private Visibility __IsFailSolution = Visibility.Collapsed;
        public Visibility IsFailSolution { get { return __IsFailSolution; } set { Set(() => IsFailSolution, ref __IsFailSolution, value); } }

        // 沒有方案
        private Visibility __IsNoPlan = Visibility.Collapsed;
        public Visibility IsNoPlan { get { return __IsNoPlan; } set { Set(() => IsNoPlan, ref __IsNoPlan, value); } }

        // 60天無回款
        private Visibility __Is60Return = Visibility.Collapsed;
        public Visibility Is60Return { get { return __Is60Return; } set { Set(() => Is60Return, ref __Is60Return, value); } }

        // 約見不成功
        private Visibility __IsFailMeeting = Visibility.Collapsed;
        public Visibility IsFailMeeting { get { return __IsFailMeeting; } set { Set(() => IsFailMeeting, ref __IsFailMeeting, value); } }

        // 建議停M
        private Visibility __IsSuggestStopM = Visibility.Collapsed;
        public Visibility IsSuggestStopM { get { return __IsSuggestStopM; } set { Set(() => IsSuggestStopM, ref __IsSuggestStopM, value); } }

        // 停M
        private Visibility __IsCreditTypeStopM = Visibility.Collapsed;
        public Visibility IsCreditTypeStopM { get { return __IsCreditTypeStopM; } set { Set(() => IsCreditTypeStopM, ref __IsCreditTypeStopM, value); } }

        // 失聯
        private Visibility __IsLostContact = Visibility.Collapsed;
        public Visibility IsLostContact { get { return __IsLostContact; } set { Set(() => IsLostContact, ref __IsLostContact, value); } }

        // 黑名單
        private Visibility __IsBlackList = Visibility.Collapsed;
        public Visibility IsBlackList { get { return __IsBlackList; } set { Set(() => IsBlackList, ref __IsBlackList, value); } }

        // 資產處理中
        private Visibility __IsAssetsProcess = Visibility.Collapsed;
        public Visibility IsAssetsProcess { get { return __IsAssetsProcess; } set { Set(() => IsAssetsProcess, ref __IsAssetsProcess, value); } }

        // 分期還款
        private Visibility __IstInstallments = Visibility.Collapsed;
        public Visibility IstInstallments { get { return __IstInstallments; } set { Set(() => IstInstallments, ref __IstInstallments, value); } }

        // 額度屆滿
        private Visibility __IsCreditOver = Visibility.Collapsed;
        public Visibility IsCreditOver { get { return __IsCreditOver; } set { Set(() => IsCreditOver, ref __IsCreditOver, value); } }

        // HOLD佣
        private Visibility __IsHoldComm = Visibility.Collapsed;
        public Visibility IsHoldComm { get { return __IsHoldComm; } set { Set(() => IsHoldComm, ref __IsHoldComm, value); } }

        // 月息綑綁
        private Visibility __IsMthIntreLate = Visibility.Collapsed;
        public Visibility IsMthIntreLate { get { return __IsMthIntreLate; } set { Set(() => IsMthIntreLate, ref __IsMthIntreLate, value); } }

        // 直接授信
        private Visibility __IsDirectCreditAcc = Visibility.Collapsed;
        public Visibility IsDirectCreditAcc { get { return __IsDirectCreditAcc; } set { Set(() => IsDirectCreditAcc, ref __IsDirectCreditAcc, value); } }

        // 小額
        private Visibility __IsSmallAmount = Visibility.Collapsed;
        public Visibility IsSmallAmount { get { return __IsSmallAmount; } set { Set(() => IsSmallAmount, ref __IsSmallAmount, value); } }

        // 達標
        private Visibility __IsCompliance = Visibility.Collapsed;
        public Visibility IsCompliance { get { return __IsCompliance; } set { Set(() => IsCompliance, ref __IsCompliance, value); } }

        private List<Option> __LabelItemSource;
        public List<Option> LabelItemSource {
            get {
                if (__LabelItemSource == null) {
                    __LabelItemSource = new List<Option>(Func.Get_ValueSource("CCCONTACTLABEL", false));
                }
                return __LabelItemSource;
            }
        }
        #endregion Label

        #region Data List
        //<!--信貸額概況 CreditStatus V2-->
        //private ObservableCollection<GetAgentSummaryCredit_UpLvl_V2Result> __agentSummaryCredit_Summary_UpLv_V2 = new ObservableCollection<GetAgentSummaryCredit_UpLvl_V2Result>();
        //public ObservableCollection<GetAgentSummaryCredit_UpLvl_V2Result> AgentSummaryCredit_Summary_UpLv_V2
        //{
        //    get { return __agentSummaryCredit_Summary_UpLv_V2; }
        //    set { Set(() => AgentSummaryCredit_Summary_UpLv_V2, ref __agentSummaryCredit_Summary_UpLv_V2, value); }
        //}

        private ObservableCollection<GetAgentSummaryCredit_UpLvl_V3Result> __agentSummaryCredit_Summary_UpLv_V3 = new ObservableCollection<GetAgentSummaryCredit_UpLvl_V3Result>();
        public ObservableCollection<GetAgentSummaryCredit_UpLvl_V3Result> AgentSummaryCredit_Summary_UpLv_V3 {
            get { return __agentSummaryCredit_Summary_UpLv_V3; }
            set { Set(() => AgentSummaryCredit_Summary_UpLv_V3, ref __agentSummaryCredit_Summary_UpLv_V3, value); }
        }


        private ObservableCollection<GetCreditControlAgent_UpLvlResult> __PopCredit_Summary = new ObservableCollection<GetCreditControlAgent_UpLvlResult>();
        public ObservableCollection<GetCreditControlAgent_UpLvlResult> PopCredit_Summary { get { return __PopCredit_Summary; } set { Set(() => PopCredit_Summary, ref __PopCredit_Summary, value); } }


        private ObservableCollection<GetCreditControlAgent_UpLvl_DtlResult> __PopCredit_Summary_Dtl = new ObservableCollection<GetCreditControlAgent_UpLvl_DtlResult>();
        public ObservableCollection<GetCreditControlAgent_UpLvl_DtlResult> PopCredit_Summary_Dtl { get { return __PopCredit_Summary_Dtl; } set { Set(() => PopCredit_Summary_Dtl, ref __PopCredit_Summary_Dtl, value); } }


        private ObservableCollection<GetCreditControlAgent_UpLvl_AgentLevelResult> __PopCredit_Summary_AgLv = new ObservableCollection<GetCreditControlAgent_UpLvl_AgentLevelResult>();
        public ObservableCollection<GetCreditControlAgent_UpLvl_AgentLevelResult> PopCredit_Summary_AgLv { get { return __PopCredit_Summary_AgLv; } set { Set(() => PopCredit_Summary_AgLv, ref __PopCredit_Summary_AgLv, value); } }

        private ObservableCollection<GetCreditControlAgent_UpLvlResult> __PopCredit_Summary_UpLv = new ObservableCollection<GetCreditControlAgent_UpLvlResult>();
        public ObservableCollection<GetCreditControlAgent_UpLvlResult> PopCredit_Summary_UpLv { get { return __PopCredit_Summary_UpLv; } set { Set(() => PopCredit_Summary_UpLv, ref __PopCredit_Summary_UpLv, value); } }


        private ObservableCollection<GetCreditControlAgent_UpLvl_DtlResult> __PopCredit_Summary_UpLv_Dtl = new ObservableCollection<GetCreditControlAgent_UpLvl_DtlResult>();
        public ObservableCollection<GetCreditControlAgent_UpLvl_DtlResult> PopCredit_Summary_UpLv_Dtl { get { return __PopCredit_Summary_UpLv_Dtl; } set { Set(() => PopCredit_Summary_UpLv_Dtl, ref __PopCredit_Summary_UpLv_Dtl, value); } }


        private ObservableCollection<GetCreditControlAgent_UpLvl_AgentLevelResult> __PopCredit_Summary_UpLv_AgLv = new ObservableCollection<GetCreditControlAgent_UpLvl_AgentLevelResult>();
        public ObservableCollection<GetCreditControlAgent_UpLvl_AgentLevelResult> PopCredit_Summary_UpLv_AgLv { get { return __PopCredit_Summary_UpLv_AgLv; } set { Set(() => PopCredit_Summary_UpLv_AgLv, ref __PopCredit_Summary_UpLv_AgLv, value); } }


        private ObservableCollection<GetMonthlyInterestResult> __PopMonthlyInterest = new ObservableCollection<GetMonthlyInterestResult>();
        public ObservableCollection<GetMonthlyInterestResult> PopMonthlyInterest { get { return __PopMonthlyInterest; } set { Set(() => PopMonthlyInterest, ref __PopMonthlyInterest, value); } }


        private ObservableCollection<GetAgentTreeResult> __AgentTreeData;
        public ObservableCollection<GetAgentTreeResult> AgentTreeData { get { return __AgentTreeData; } set { Set(() => AgentTreeData, ref __AgentTreeData, value); } }


        private GetCreditControlAgentResult __CreditControlAgent;
        public GetCreditControlAgentResult CreditControlAgent {
            get { return __CreditControlAgent; }
            set { Set(() => CreditControlAgent, ref __CreditControlAgent, value); }
        }


        private ObservableCollection<GetCreditControl_AgentAuthResult> __AgentAuthByDataList = new ObservableCollection<GetCreditControl_AgentAuthResult>();
        public ObservableCollection<GetCreditControl_AgentAuthResult> AgentAuthByDataList {
            get { return __AgentAuthByDataList; }
            private set {
                Set(() => AgentAuthByDataList, ref __AgentAuthByDataList, value);
            }
        }

        private ObservableCollection<GetAgentRelation_DisplayResult> __RelateAgentData;
        public ObservableCollection<GetAgentRelation_DisplayResult> RelateAgentData {
            get { return __RelateAgentData; }
            set {
                Set(() => RelateAgentData, ref __RelateAgentData, value);
            }
        }

        private ObservableCollection<GetAgentRelation_DisplayResult> __RelateAgent_OtherData;
        public ObservableCollection<GetAgentRelation_DisplayResult> RelateAgent_OtherData {
            get { return __RelateAgent_OtherData; }
            set { Set(() => RelateAgent_OtherData, ref __RelateAgent_OtherData, value); }
        }

        //<!--資產-->
        private ObservableCollection<GetCreditControlAgentDocumentResult> __DocumentData;
        public ObservableCollection<GetCreditControlAgentDocumentResult> DocumentData {
            get { return __DocumentData; }
            set { Set(() => DocumentData, ref __DocumentData, value); }
        }

        private ObservableCollection<GetCreditControlAppointmentResult> __CreditAppointmentData;
        public ObservableCollection<GetCreditControlAppointmentResult> CreditAppointmentData {
            get { return __CreditAppointmentData; }
            set { Set(() => CreditAppointmentData, ref __CreditAppointmentData, value); }
        }

        private ObservableCollection<GetCreditControlContactNoContactLstResult> __NoResponseLstData;
        public ObservableCollection<GetCreditControlContactNoContactLstResult> NoResponseLstData {
            get { return __NoResponseLstData; }
            set { Set(() => NoResponseLstData, ref __NoResponseLstData, value); }
        }


        private List<GetCreditControlMarkerReturnChartResult> __MarkerReturnChartData;
        public List<GetCreditControlMarkerReturnChartResult> MarkerReturnChartData {
            get { return __MarkerReturnChartData; }
            set { Set(() => MarkerReturnChartData, ref __MarkerReturnChartData, value); }
        }


        //轉碼
        private ObservableCollection<GetCreditControlAgentRollingResult> __creditControlAgentRolling = new ObservableCollection<GetCreditControlAgentRollingResult>();
        public ObservableCollection<GetCreditControlAgentRollingResult> CreditControlAgentRolling {
            get { return __creditControlAgentRolling; }
            set { Set(() => CreditControlAgentRolling, ref __creditControlAgentRolling, value); }
        }

        // 聯絡人
        //private ObservableCollection<GetCreditControlAgentContactPersonResult> _ContactPersonData;
        //public ObservableCollection<GetCreditControlAgentContactPersonResult> ContactPersonData {
        //    get { return _ContactPersonData; }
        //    set { Set(() => ContactPersonData, ref _ContactPersonData, value); }
        //}


        // 貸款
        //private ObservableCollection<GetCreditControlAgentIOUOutstandingResult> __IOUOutstandingData;
        //public ObservableCollection<GetCreditControlAgentIOUOutstandingResult> IOUOutstandingData {
        //    get { return __IOUOutstandingData; }
        //    set { Set(() => IOUOutstandingData, ref __IOUOutstandingData, value); }
        //}

        //// 還款記錄 
        //private ObservableCollection<GetCreditControlAgentIOUReturnResult> __AgentIOUReturnData;
        //public ObservableCollection<GetCreditControlAgentIOUReturnResult> AgentIOUReturnData {
        //    get { return __AgentIOUReturnData; }
        //    set { Set(() => AgentIOUReturnData, ref __AgentIOUReturnData, value); }
        //}


        private ObservableCollection<GetCreditControlMaxCreditMarkerResult> __MaxCreditMarkerData = new ObservableCollection<GetCreditControlMaxCreditMarkerResult>();
        public ObservableCollection<GetCreditControlMaxCreditMarkerResult> MaxCreditMarkerData {
            get { return __MaxCreditMarkerData; }
            set { Set(() => MaxCreditMarkerData, ref __MaxCreditMarkerData, value); }
        }


        private ObservableCollection<GetCreditControlOverCreditMarkerResult> __OverCreditMarkerData = new ObservableCollection<GetCreditControlOverCreditMarkerResult>();
        public ObservableCollection<GetCreditControlOverCreditMarkerResult> OverCreditMarkerData {
            get { return __OverCreditMarkerData; }
            set { Set(() => OverCreditMarkerData, ref __OverCreditMarkerData, value); }
        }

        private GetCreditControlAppointmentAnalysisResult __AppointmentAnalysis = new GetCreditControlAppointmentAnalysisResult();
        public GetCreditControlAppointmentAnalysisResult AppointmentAnalysis {
            get { return __AppointmentAnalysis; }
            set { Set(() => AppointmentAnalysis, ref __AppointmentAnalysis, value); }
        }


        private ObservableCollection<GetCreditControlAppointmentAnalysisListResult> __NoAppointmentLstData = new ObservableCollection<GetCreditControlAppointmentAnalysisListResult>();
        public ObservableCollection<GetCreditControlAppointmentAnalysisListResult> NoAppointmentLstData {
            get { return __NoAppointmentLstData; }
            set { Set(() => NoAppointmentLstData, ref __NoAppointmentLstData, value); }
        }


        private CreaditMarkerAnalysis __MarkerAnalysis = new CreaditMarkerAnalysis();
        public CreaditMarkerAnalysis MarkerAnalysis {
            get { return __MarkerAnalysis; }
            set { Set(() => MarkerAnalysis, ref __MarkerAnalysis, value); }
        }


        // 借貸追蹤
        private ObservableCollection<GetCreditControlCustWinLossTranListResult> __CustWinLossTranDataList = new ObservableCollection<GetCreditControlCustWinLossTranListResult>();
        public ObservableCollection<GetCreditControlCustWinLossTranListResult> CustWinLossTranDataList {
            get { return __CustWinLossTranDataList; }
            private set {
                Set(() => CustWinLossTranDataList, ref __CustWinLossTranDataList, value);
            }
        }


        private ObservableCollection<GetCreditControl_AllIOUTraceResult> __AllIOUTraceDataList = new ObservableCollection<GetCreditControl_AllIOUTraceResult>();
        public ObservableCollection<GetCreditControl_AllIOUTraceResult> AllIOUTraceDataList {
            get { return __AllIOUTraceDataList; }
            private set {
                Set(() => AllIOUTraceDataList, ref __AllIOUTraceDataList, value);
            }
        }

        //private string _creditApproveDate = string.Empty;
        //public string CreditApproveDate {
        //    get { return _creditApproveDate; }
        //    private set {
        //        Set(() => CreditApproveDate, ref _creditApproveDate, value);
        //    }
        //}

        private string _creditExpiryDate = string.Empty;
        public string CreditExpiryDate {
            get { return _creditExpiryDate; }
            private set {
                Set(() => CreditExpiryDate, ref _creditExpiryDate, value);
            }
        }

        private string _creditDate = string.Empty;
        public string CreditDate {
            get { return _creditDate; }
            private set {
                Set(() => CreditDate, ref _creditDate, value);
            }
        }

        private string __SelectedCurrency = "HKD";
        public string SelectedCurrency {
            get {
                return __SelectedCurrency;
            }
            set {
                Set(() => SelectedCurrency, ref __SelectedCurrency, value);
                Load_AgentSummary_CreditInfo_V3(_SelectedAgentCodeIn, __SelectedCurrency);
            }
        }

        private Visibility _CreditStatusUnHidenVis = Visibility.Visible;
        public Visibility CreditStatusUnHidenVis { get { return _CreditStatusUnHidenVis; } set { Set(() => CreditStatusUnHidenVis, ref _CreditStatusUnHidenVis, value); } }

        private Visibility _CreditStatusHidenVis = Visibility.Collapsed;
        public Visibility CreditStatusHidenVis { get { return _CreditStatusHidenVis; } set { Set(() => CreditStatusHidenVis, ref _CreditStatusHidenVis, value); } }



        private Visibility _MarkerReturnUnHidenVis = Visibility.Visible;
        public Visibility MarkerReturnUnHidenVis { get { return _MarkerReturnUnHidenVis; } set { Set(() => MarkerReturnUnHidenVis, ref _MarkerReturnUnHidenVis, value); } }

        private Visibility _MarkerReturnHidenVis = Visibility.Collapsed;
        public Visibility MarkerReturnHidenVis { get { return _MarkerReturnHidenVis; } set { Set(() => MarkerReturnHidenVis, ref _MarkerReturnHidenVis, value); } }

        private ScrollBarVisibility _ReturnScrollVis = ScrollBarVisibility.Disabled;
        public ScrollBarVisibility ReturnScrollVis { get { return _ReturnScrollVis; } set { Set(() => ReturnScrollVis, ref _ReturnScrollVis, value); } }

        private string _PanelHeight = "70";
        public string PanelHeight { get { return _PanelHeight; } set { Set(() => PanelHeight, ref _PanelHeight, value); } }

        private string _ReturnPanelHeight = "8";
        public string ReturnPanelHeight { get { return _ReturnPanelHeight; } set { Set(() => ReturnPanelHeight, ref _ReturnPanelHeight, value); } }



        #endregion Data List

        #region Chart
        private List<KeyValuePair<string, decimal>> __ReturnColumnPenalty;
        public List<KeyValuePair<string, decimal>> ReturnColumnPenalty { get { return __ReturnColumnPenalty; } set { Set(() => ReturnColumnPenalty, ref __ReturnColumnPenalty, value); } }

        private List<KeyValuePair<string, decimal>> __ReturnColumnMarkerAnalysis;
        public List<KeyValuePair<string, decimal>> ReturnColumnMarkerAnalysis { get { return __ReturnColumnMarkerAnalysis; } set { Set(() => ReturnColumnMarkerAnalysis, ref __ReturnColumnMarkerAnalysis, value); } }

        private List<KeyValuePair<string, decimal>> __ReturnColumnNotExpired;
        public List<KeyValuePair<string, decimal>> ReturnColumnNotExpired { get { return __ReturnColumnNotExpired; } set { Set(() => ReturnColumnNotExpired, ref __ReturnColumnNotExpired, value); } }

        private List<KeyValuePair<string, decimal>> __ReturnColumnExpired;
        public List<KeyValuePair<string, decimal>> ReturnColumnExpired { get { return __ReturnColumnExpired; } set { Set(() => ReturnColumnExpired, ref __ReturnColumnExpired, value); } }

        private List<KeyValuePair<string, decimal>> __ReturnColumnAll;
        public List<KeyValuePair<string, decimal>> ReturnColumnAll { get { return __ReturnColumnAll; } set { Set(() => ReturnColumnAll, ref __ReturnColumnAll, value); } }

        private List<KeyValuePair<string, decimal>> __MarkerReturnProportion;
        public List<KeyValuePair<string, decimal>> MarkerReturnProportion { get { return __MarkerReturnProportion; } set { Set(() => MarkerReturnProportion, ref __MarkerReturnProportion, value); } }

        private List<KeyValuePair<string, decimal>> __MarkerReturnProportionDtl;
        public List<KeyValuePair<string, decimal>> MarkerReturnProportionDtl { get { return __MarkerReturnProportionDtl; } set { Set(() => MarkerReturnProportionDtl, ref __MarkerReturnProportionDtl, value); } }

        private List<KeyValuePair<string, decimal>> __ResponseProportionDtl;
        public List<KeyValuePair<string, decimal>> ResponseProportionDtl { get { return __ResponseProportionDtl; } set { Set(() => ResponseProportionDtl, ref __ResponseProportionDtl, value); } }

        private List<KeyValuePair<string, decimal>> __ResponseProportion;
        public List<KeyValuePair<string, decimal>> ResponseProportion { get { return __ResponseProportion; } set { Set(() => ResponseProportion, ref __ResponseProportion, value); } }

        private List<KeyValuePair<string, decimal>> __NoResponseProportionDtl;
        public List<KeyValuePair<string, decimal>> NoResponseProportionDtl { get { return __NoResponseProportionDtl; } set { Set(() => NoResponseProportionDtl, ref __NoResponseProportionDtl, value); } }

        private List<KeyValuePair<string, decimal>> __RollingProportion;
        public List<KeyValuePair<string, decimal>> RollingProportion { get { return __RollingProportion; } set { Set(() => RollingProportion, ref __RollingProportion, value); } }
        #endregion        

        #region 跟進組別詳細
        private List<GetAgentFollowGroupDetail_CreditControlResult> __MainResponseStaffLst = new List<GetAgentFollowGroupDetail_CreditControlResult>();
        private List<GetAgentFollowGroupDetail_CreditControlResult> __BdGroupLst = new List<GetAgentFollowGroupDetail_CreditControlResult>();
        private List<GetAgentFollowGroupDetail_CreditControlResult> __MarketResponseStaffLst = new List<GetAgentFollowGroupDetail_CreditControlResult>();
        private List<GetAgentFollowGroupDetail_CreditControlResult> __OverseaResponseStaffLst = new List<GetAgentFollowGroupDetail_CreditControlResult>();

        public List<GetAgentFollowGroupDetail_CreditControlResult> MainResponseStaffLst {
            get {
                return __MainResponseStaffLst;
            }
            private set {
                Set(() => MainResponseStaffLst, ref __MainResponseStaffLst, value);
            }
        }

        public List<GetAgentFollowGroupDetail_CreditControlResult> BdGroupLst {
            get {
                return __BdGroupLst;
            }
            private set {
                Set(() => BdGroupLst, ref __BdGroupLst, value);
            }
        }

        public List<GetAgentFollowGroupDetail_CreditControlResult> MarketResponseStaffLst {
            get {
                return __MarketResponseStaffLst;
            }
            private set {
                Set(() => MarketResponseStaffLst, ref __MarketResponseStaffLst, value);
            }
        }

        public List<GetAgentFollowGroupDetail_CreditControlResult> OverseaResponseStaffLst {
            get {
                return __OverseaResponseStaffLst;
            }
            private set {
                Set(() => OverseaResponseStaffLst, ref __OverseaResponseStaffLst, value);
            }
        }
        #endregion

        #region Command
        private ICommand _PopPageCommand;
        public ICommand PopPageCommand {
            get {
                if (_PopPageCommand == null) {
                    _PopPageCommand = new RelayCommand<object>((param) => Pop_Page(param as object));
                }
                return _PopPageCommand;
            }
        }

        private ICommand _editDocGrid;
        public ICommand editDocGrid {
            get {
                if (_editDocGrid == null) {
                    _editDocGrid = new RelayCommand<object>((param) => EditDocData(param));
                }
                return _editDocGrid;
            }
        }


        private ICommand _downloadDocGrid;
        public ICommand downloadDocGrid {
            get {
                if (_downloadDocGrid == null) {
                    _downloadDocGrid = new RelayCommand<object>((param) => DownloadDocFile(param));
                }
                return _downloadDocGrid;
            }
        }

        private ICommand _previewDocGrid;
        public ICommand previewDocGrid {
            get {
                if (_previewDocGrid == null) {
                    _previewDocGrid = new RelayCommand<object>((param) => PreviewDocFile(param));
                }
                return _previewDocGrid;
            }
        }

        private ICommand _editAppointmentGrid;
        public ICommand editAppointmentGrid {
            get {
                if (_editAppointmentGrid == null) {
                    _editAppointmentGrid = new RelayCommand<object>((param) => EditAppointmentData(param));
                }
                return _editAppointmentGrid;
            }
        }

        private ICommand __Set_AgentRelate;
        public ICommand Set_AgentRelate {
            get {
                if (__Set_AgentRelate == null) {
                    __Set_AgentRelate = new RelayCommand(() => Set_AgentRelation('N'));
                }
                return __Set_AgentRelate;
            }
        }


        private ICommand __Set_AgentRelate_Other;
        public ICommand Set_AgentRelate_Other {
            get {
                if (__Set_AgentRelate_Other == null) {
                    __Set_AgentRelate_Other = new RelayCommand(() => Set_AgentRelation('Y'));
                }
                return __Set_AgentRelate_Other;
            }
        }


        private ICommand __SearchRollingAmt;
        public ICommand SearchRollingAmt {
            get {
                if (__SearchRollingAmt == null)
                    __SearchRollingAmt = new RelayCommand(Load_AgentRolling);
                return __SearchRollingAmt;
            }
        }


        private ICommand __SearchMarkerReturnChart;
        public ICommand SearchMarkerReturnChart {
            get {
                if (__SearchMarkerReturnChart == null)
                    __SearchMarkerReturnChart = new RelayCommand(Load_MarkerReturnChart);
                return __SearchMarkerReturnChart;
            }
        }


        private ICommand __SearchMarkerAnalysisChart;
        public ICommand SearchMarkerAnalysisChart {
            get {
                if (__SearchMarkerAnalysisChart == null)
                    __SearchMarkerAnalysisChart = new RelayCommand(Load_MarkerAnalysisChart);
                return __SearchMarkerAnalysisChart;
            }
        }


        private ICommand __SearchMarkerReturnDtlChart;
        public ICommand SearchMarkerReturnDtlChart {
            get {
                if (__SearchMarkerReturnDtlChart == null)
                    __SearchMarkerReturnDtlChart = new RelayCommand(Load_MarkerReturnDtlChart);
                return __SearchMarkerReturnDtlChart;
            }
        }


        private ICommand __SearchRollingChart;
        public ICommand SearchRollingChart {
            get {
                if (__SearchRollingChart == null)
                    __SearchRollingChart = new RelayCommand(Load_RollingChart);
                return __SearchRollingChart;
            }
        }

        private ICommand _BookMarkCommand;
        public ICommand BookMarkCommand {
            get {
                if (_BookMarkCommand == null) {
                    _BookMarkCommand = new RelayCommand(Set_BookMark);
                }
                return _BookMarkCommand;
            }
        }

        private ICommand _AttentionCommand;
        public ICommand AttentionCommand {
            get {
                if (_AttentionCommand == null) {
                    _AttentionCommand = new RelayCommand(Set_Attention);
                }
                return _AttentionCommand;
            }
        }

        private ICommand _GroupCommand;
        public ICommand GroupCommand {
            get {
                if (_GroupCommand == null) {
                    _GroupCommand = new RelayCommand(Set_Group);
                }
                return _GroupCommand;
            }
        }

        private ICommand _CreditStatusHidenCommand;
        public ICommand CreditStatusHidenCommand {
            get {
                if (_CreditStatusHidenCommand == null) {
                    _CreditStatusHidenCommand = new RelayCommand(SetCreditStatusHiden);
                }
                return _CreditStatusHidenCommand;
            }
        }

        private ICommand _MarkerReturnHidenCommand;
        public ICommand MarkerReturnHidenCommand {
            get {
                if (_MarkerReturnHidenCommand == null) {
                    _MarkerReturnHidenCommand = new RelayCommand(SetMarkerReturnHiden);
                }
                return _MarkerReturnHidenCommand;
            }
        }



        private ICommand __dialCommand;
        public ICommand DialCommand {
            get {
                if (__dialCommand == null) {
                    __dialCommand = new RelayCommand<object>((param) => OnDialCommand(param));
                }
                return __dialCommand;
            }
        }
        #endregion Command

        #region Function
        public void SelectedAgent(string pAgentCodeIn) {
            foreach (Share.Models.Option item in LabelItemSource) {
                item.IsSelected = false;
            }
            if (string.IsNullOrEmpty(pAgentCodeIn)) {
                //_creditApproveDate = string.Empty;
                _creditExpiryDate = string.Empty;
                _SelectedAgentCodeIn = string.Empty;
                IsShowPersionalStatus = false;
                IsShowReturnRecords = false;
                IsShowCreditStatus = false;
                IsShowRollingStatus = false;
                IsContactStatus = false;
                IsDataAnalysisStatus = false;

                CreditControlAgent = null;
                AgentTreeData = null;
                RelateAgentData = null;
                RelateAgent_OtherData = null;
                DocumentData = null;
                ContactDtlResult = null;
                AgentAuthByDataList = null;
                NoResponseLstData = null;
                CreditControlAgentRolling = null;
                AppointmentAnalysis = null;
                NoAppointmentLstData = null;
                CustWinLossTranDataList = null;
                AllIOUTraceDataList = null;

                UcPhotoVM = null;
            } else {
                if (_SelectedAgentCodeIn != null && _SelectedAgentCodeIn != pAgentCodeIn) {
                    CreditStatusUnHidenVis = Visibility.Visible;
                    CreditStatusHidenVis = Visibility.Collapsed;
                    MarkerReturnUnHidenVis = Visibility.Visible;
                    MarkerReturnHidenVis = Visibility.Collapsed;
                    ReturnScrollVis = ScrollBarVisibility.Disabled;

                    PanelHeight = "70";
                    ReturnPanelHeight = "8";
                    DoScrollToTop = true;
                }

                _SelectedAgentCodeIn = pAgentCodeIn;

                // 個人資料
                Load_PersonalData(pAgentCodeIn);
                IsShowPersionalStatus = true;

                //還款記錄
                Load_ReturnInfo(pAgentCodeIn);
                IsShowReturnRecords = true;


                // 批額資料
                Load_CreditInfo(pAgentCodeIn);
                IsShowCreditStatus = true;

                // 轉碼
                Load_AgentRolling(pAgentCodeIn);
                IsShowRollingStatus = true;

                // 聯絡資料
                Load_AgentContactDetail(pAgentCodeIn);
                IsContactStatus = true;

                // 數據分析
                Load_DataAnalysis(pAgentCodeIn);
                IsDataAnalysisStatus = true;

            }

            Load_LabelDisplay(pAgentCodeIn);
        }

        #region Load Data
        //private async void LoadAgentCredit(string pAgentCodeIn) {
        //    IsBusy = true;
        //    try {
        //        GetAgentCredit_AgentCodeInRt _rt = new GetAgentCredit_AgentCodeInRt() { pAgentCodeIn = pAgentCodeIn, bUserLineGrp = LoginInfo.wLineGrp };
        //        GetAgentCredit_AgentCodeInRp _u = await _repository.GetAgentCredit_AgentCodeIn(_rt);
        //        if (_u.msg == "OK") {
        //            if (_u.wRecordCount > 0) {
        //                CreditApproveDate = Lang.wCreditDate + ": " + Convert.ToDateTime(_u.wLst.Where(x => x.wStatus.Equals('O')).OrderBy(x => x.wUpdDt).FirstOrDefault().wUpdDt).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
        //            } 

        //        } else {
        //            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
        //        }
        //    } finally {
        //        IsBusy = false;
        //    }

        //}

        private void Load_AgentRolling() {
            if (CreditControlAgent == null)
                return;

            try {
                IsRollingStatusBusy = true;
                Load_AgentRolling(CreditControlAgent.wAgentCodeIn);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError);
            } finally {
                IsRollingStatusBusy = false;
                if (IsShowRollingStatus == false)
                    Check_Detail("ROLLINGSTATUS");
                if (IsContactStatus == false)
                    Check_Detail("CONTACTSTATUS");
            }
        }

        private async void Load_AgentRolling(string pAgentCodeIn) {
            try {
                IsRollingStatusBusy = true;
                GetCreditControlAgentRollingRp _u = await _repository.GetCreditControlAgentRollingAsync(new GetCreditControlAgentRollingRt() { pAgentCodeIn = pAgentCodeIn, pYearMth = UcDateVM.wYearMth, pIncludeDownLine = (IsShowRollingWholeLine == true ? 'Y' : 'N') });

                if (_u.wRecordCount > 0) {
                    CreditControlAgentRolling = new ObservableCollection<GetCreditControlAgentRollingResult>(_u.wLst);
                } else {
                    CreditControlAgentRolling = null;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError);
            } finally {
                IsRollingStatusBusy = false;
                if (IsShowRollingStatus == false)
                    Check_Detail("ROLLINGSTATUS");
                if (IsContactStatus == false)
                    Check_Detail("CONTACTSTATUS");
            }
        }
        #endregion Load Data

        #region PropertyChanged
        private void ContactResult_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wSolutionExtDay":
                    if (wSolutionExpDate != null) {
                        ContactDtlResult.wSolutionExpDate = ((DateTime)wSolutionExpDate).AddDays(ContactDtlResult.wSolutionExtDay);
                    }
                    if (ContactDtlResult.wSolutionExtDay == 0) {
                        IsEnabled_wSolutionExpDate = true;
                    } else {
                        IsEnabled_wSolutionExpDate = false;
                    }
                    break;

                case "wResponseStatus":
                    switch (ContactDtlResult.wResponseStatus) {
                        case "ReceiveCall":
                        case "OtherPplReceiveCall":
                        case "TEXTREPLAY":
                            ContactDtlResult.wCannotContactDate = null;
                            break;

                        default:
                            if (ContactDtlResult.wCannotContactDate == null) {
                                ContactDtlResult.wCannotContactDate = DateTime.Now;
                            }
                            break;
                    }
                    break;

                case "wAppointmentStatus":
                case "wAppointmentDate":
                    //if (ContactDtlResult.wAppointmentStatus == "SUCCESS" && OldAppointmentStatus == ContactDtlResult.wAppointmentStatus) {
                    //    if (ContactDtlResult.wAppointmentDate != OldAppointmentDate && 
                    //        ContactDtlResult.wAppointmentDate != null && OldAppointmentDate != null &&
                    //        ContactDtlResult.wAppointmentDate > OldAppointmentDate) {
                    //        ContactDtlResult.wAppointmentDay = OldAppointmentDay + 1;
                    //    }
                    //    else {
                    //        ContactDtlResult.wAppointmentDay = OldAppointmentDay;
                    //    }
                    //} else {
                    //    ContactDtlResult.wAppointmentDay = 0;
                    //}
                    break;
            }
        }
        #endregion

        #region Command Function
        private void EditDocData(object pRecord) {
            GetCreditControlAgentDocumentResult selectedItem = (GetCreditControlAgentDocumentResult)pRecord;
            CreatePopup(typeof(PopupUploadFileView).Module.Name, typeof(PopupUploadFileView).FullName, "CCAsset_PopupUploadFileView", new UploadFileModel() {
                wRefRID = CreditControlAgent.wAgentCodeIn,
                wDesc = selectedItem.wDesc,
                wFile = selectedItem.wDocName + "." + selectedItem.wDocExt,
                RowID = selectedItem.RowID,
                wStatus = selectedItem.wStatus,
                wCategory = FileCategory.AGENT.ToString(),
                wType = selectedItem.wType,
                pShowType = (FileType.CC_DOC | FileType.ASSET | FileType.CONTRACT | FileType.RECORD),
                wFileName = selectedItem.wDocName,
                wFileExt = selectedItem.wDocExt,
                wByteFile = selectedItem.wFileData.Bytes,
                wRefTable = "mAgent"
            }, true, ActionType.EDIT);
        }

        private void DownloadDocFile(object pRecord) {
            GetCreditControlAgentDocumentResult selectedItem = (GetCreditControlAgentDocumentResult)pRecord;
            byte[] _byteFile = Download(selectedItem.wRefRID.ToString(), (long)selectedItem.RowID);

            //Stream stream = new MemoryStream(_byteFile);
            using (var _ms = new MemoryStream(_byteFile)) {
                SaveFileDialog file = new SaveFileDialog();
                file.ShowDialog();

                if (file.FileName != "") {
                    File.WriteAllBytes(file.FileName + "." + selectedItem.wDocExt, _byteFile);
                }
            }

            _byteFile = new byte[0];
        }

        private void PreviewDocFile(object pRecord) {
            GetCreditControlAgentDocumentResult selectedItem = (GetCreditControlAgentDocumentResult)pRecord;
            byte[] _byteFile = Download(selectedItem.wRefRID.ToString(), (long)selectedItem.RowID);

            CreatePopup(typeof(PopupDocPreviewView), "", new UploadFileModel() {
                wRefRID = selectedItem.wRefRID.ToString(),
                wDesc = selectedItem.wDesc,
                wFile = selectedItem.wDocName + selectedItem.wDocExt,
                RowID = selectedItem.RowID,
                wStatus = selectedItem.wStatus,
                wType = selectedItem.wType,
                wRefTable = selectedItem.wRefTable,
                wCategory = selectedItem.wCategory,
                wByteFile = _byteFile,
                wFileExt = selectedItem.wDocExt,
                wFileName = selectedItem.wDocName,
                pAllByteFiles = null,
                wDocumentByCategoryTypeLst = null
            }, true);
        }

        private void EditAppointmentData(object pRecord) {
            GetCreditControlAppointmentResult selectedItem = (GetCreditControlAppointmentResult)pRecord;
            CreatePopup(typeof(CreditControlAppointmentView), "CreditControlLstV2", new ModelBase() { bAgentCodeIn = selectedItem.wAgentCodeIn, bRowID = selectedItem.RowID }, true, ActionType.EDIT);
        }

        private void Set_AgentRelation(Char pOtherAgent) {
            if (CreditControlAgent != null) {
                if (CreatePopup(typeof(PopupAgentRelateView).Module.Name,
                    typeof(PopupAgentRelateView).FullName,
                    "CREDIT_CONTROL_AGENTRELATE",
                    new ModelBase() { bAgentCodeIn = CreditControlAgent.wAgentCodeIn, bRt = new GetAgentRelationRt() { pAgentCodeIn = CreditControlAgent.wAgentCodeIn, pOtherAgent = pOtherAgent } },
                    false,
                    ActionType.EDIT)) {
                    if (pOtherAgent == 'N') {
                        Load_RelateAgentData(CreditControlAgent.wAgentCodeIn);
                    } else {
                        Load_RelateAgent_OtherData(CreditControlAgent.wAgentCodeIn);
                    }
                }
            }
        }

        #region 個人資料
        private void Load_PersonalData(string pAgentCodeIn) {
            //LoadAgentCredit(pAgentCodeIn);
            Load_AgentData(pAgentCodeIn);
            Load_AgentTree(pAgentCodeIn);
            Load_AgentAuthData(pAgentCodeIn);
            Load_RelateAgentData(pAgentCodeIn);
            Load_RelateAgent_OtherData(pAgentCodeIn);
        }

        public async void Load_AgentData(string pAgentCodeIn) {
            CreditControlAgent = null;
            IsPersonalStatusBusy = true;
            try {
                GetCreditControlAgentRp _u = await _repository.GetCreditControlAgentAsync(new GetCreditControlAgentRt() {
                    pAgentCodeIn = pAgentCodeIn,
                });

                if (_u.wRecordCount > 0) {
                    CreditControlAgent = _u.wLst.FirstOrDefault();
                    if (CreditControlAgent.wCreditExpiryDate != null)
                        CreditExpiryDate = Lang.wCreditExpiryDate + ": " + String.Format("{0:yyyy/MM/dd}", CreditControlAgent.wCreditExpiryDate);

                    if (CreditControlAgent.wCreditDate != null)
                        CreditDate = Lang.wCreditDate + ": " + String.Format("{0:yyyy/MM/dd}", CreditControlAgent.wCreditDate);

                    //GetAgentFollowGroupDetailRp _rtn2 = await _repository.GetAgentFollowGroupDetail(pAgentCodeIn);
                    //if (_rtn2.msg == "OK" && _rtn2.wLst != null && _rtn2.wLst.Count() > 0) {
                    //    MainResponseStaffLst = _rtn2.wLst.Where(x => x.wKey == "MAIN").ToList();
                    //    BdGroupLst = _rtn2.wLst.Where(x => x.wKey == "BDGROUP").ToList();
                    //    MarketResponseStaffLst = _rtn2.wLst.Where(x => x.wKey == "MARKET").ToList();
                    //    OverseaResponseStaffLst = _rtn2.wLst.Where(x => x.wKey == "OVERSEA").ToList();
                    //
                    GetAgentFollowRt _rt = new GetAgentFollowRt {
                        pAgentCodeIn = pAgentCodeIn,
                        pDeptRid = 0,
                        pStatus = 'A',
                        pLineGrp = LoginInfo.wLineGrp,
                        bPageNum = 1,
                        bPageSize = 999999
                    };

                    GetAgentFollowDtl_ByAgentCodeInRt _rt2 = new GetAgentFollowDtl_ByAgentCodeInRt {
                        pAgentCodeIn = pAgentCodeIn,
                        pStatus = 'A'
                    };

                    GetCreditControlAgentFollowDtl_ByAgentCodeInRt _rt3 = new GetCreditControlAgentFollowDtl_ByAgentCodeInRt {
                        pAgentCodeIn = pAgentCodeIn,
                        pStatus = 'A'
                    };


                    var _Task_Follow = _repository.GetAgentFollowAsync(_rt);

                    var _Task_Follow_Dtl = _repository.GetAgentFollowDtl_ByAgentCodeInAsync(_rt2);

                    var _Task_CreditControl_Follow_Dtl = _repository.GetCreditControlAgentFollowDtl_ByAgentCodeInAsync(_rt3);
                    //   var _Task_Follow = _repository.GetCreditControlAgentFollowAsync(_rt);
                    //  var _Task_Follow_Dtl = _repository.GetCreditControlAgentFollowDtl_ByAgentCodeInAsync(_rt2);

                    await Task.WhenAll(_Task_Follow, _Task_Follow_Dtl, _Task_CreditControl_Follow_Dtl);


                    CreditControlService.GetAgentFollowRp _FollowRtn = await _Task_Follow;
                    GetAgentFollowDtl_ByAgentCodeInRp _FollowDtlRtn = await _Task_Follow_Dtl;
                    GetCreditControlAgentFollowDtl_ByAgentCodeInRp _CreditControlFollowDtlRtn = await _Task_CreditControl_Follow_Dtl;

                    CreditControlAgentFollower = "";
                    if (_CreditControlFollowDtlRtn.msg == "OK" && _CreditControlFollowDtlRtn.wLst != null && _CreditControlFollowDtlRtn.wLst.Count() > 0) {
                        foreach (var item in _CreditControlFollowDtlRtn.wLst) {
                            //if (item.wIsMainInCharge == 'Y') {
                            CreditControlAgentFollower = CreditControlAgentFollower + item.wCName + " ";
                            //}
                        }
                    }


                    if (_FollowRtn.msg == "OK" && _FollowRtn.wLst != null && _FollowRtn.wLst.Count() > 0) {
                        AgentFollowList = _FollowRtn.wLst.ToList();
                    }

                    if (_FollowDtlRtn.msg == "OK" && _FollowDtlRtn.wLst != null && _FollowDtlRtn.wLst.Count() > 0) {
                        AgentFollowDtlList = _FollowDtlRtn.wLst.ToList();
                    }

                    List<AgentFollowListItem> _rtnlist = new List<AgentFollowListItem>();

                    if (AgentFollowList != null && AgentFollowList.Count > 0) {
                        bool _isStart = true;

                        if (AgentFollowList != null) {
                            foreach (var item in AgentFollowList) {

                                if (AgentFollowDtlList != null && AgentFollowDtlList.Where(x => x.wAgentFollowRid.Equals(item.RowID)).ToList().Count > 0) {

                                    UcAgentFollowViewModel _vm = new UcAgentFollowViewModel(_repository);
                                    _vm.wTeamName = _isStart ? item.wTeamName : "|  " + item.wTeamName;

                                    _vm.TeamStaffLst = AgentFollowDtlList.Where(x => x.wAgentFollowRid.Equals(item.RowID)).ToList();

                                    _rtnlist.Add(new ViewModel.UserControls.AgentFollowListItem {

                                        UcAgentFollowVM = _vm
                                    });

                                    _isStart = false;
                                }
                            }
                        }

                        this.AgentFollowVMList = _rtnlist;
                    }




                } else {
                    CreditControlAgent = null;
                }
            } finally {
                IsPersonalStatusBusy = false;
            }
        }

        private async void Load_AgentTree(string pAgentCodeIn) {
            GetAgentTreeRp _u = await GetAgentTree(pAgentCodeIn, 'Y');

            if (_u.wRecordCount > 0) {
                AgentTreeData = new ObservableCollection<GetAgentTreeResult>(_u.wLst);
            } else {
                AgentTreeData = null;
            }
        }

        private async void Load_AgentAuthData(string pAgentCodeIn) {
            AgentAuthByDataList = null;
            IsBusy = true;
            long _authID = 0;
            try {
                GetCreditControl_AgentAuthRp _u = await _repository.GetCreditControl_AgentAuthAsync(new GetCreditControl_AgentAuthRt() {
                    pAgentCodeIn = pAgentCodeIn,
                    pType = "Auth"
                });

                if (_u.wRecordCount > 0) {
                    AgentAuthByDataList = new ObservableCollection<GetCreditControl_AgentAuthResult>(_u.wLst);
                    if (AgentAuthByDataList != null && AgentAuthByDataList.Where(x => (x.wAuthIdentity ?? "").Equals(Lang.txtBossStr)).Count() > 0) {
                        _authID = AgentAuthByDataList.Where(x => (x.wAuthIdentity ?? "").Equals(Lang.txtBossStr)).FirstOrDefault().RowID;
                    }

                    Load_AgentPhoto(Int64.Parse(pAgentCodeIn), _authID);
                } else {
                    AgentAuthByDataList = null;
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void Load_AgentPhoto(long pAgentCodeIn, long pAuthAgentCodeIn) {
            long _refID = pAgentCodeIn;

            GetDocumentByRefRidRp _docRp = await _repository.GetDocumentByRefRid(new GetDocumentByRefRidRt() {
                pRefRID = pAuthAgentCodeIn,
                pCategory = FileCategory.AGENT.ToString()
            });

            if (_docRp.msg == "OK") {
                if (_docRp.wLst.Count() > 0) {
                    _refID = pAuthAgentCodeIn;
                }
            }

            UcAgentIDVM.wRefRID = _refID;
            UcAgentPassportVM.wRefRID = _refID;
            UcAgentApplicationVM.wRefRID = _refID;
            UcAgentSignatureVM.wRefRID = _refID;
            UcAgentPhotoVM.wRefRID = _refID;
            UcPhotoVM = UcAgentPhotoVM;
        }

        private async void Load_RelateAgentData(string pAgentCodeIn) {
            GetAgentRelation_DisplayRp _u = await GetAgentRelation_Display(pAgentCodeIn, 'N');

            if (_u.wRecordCount > 0) {
                RelateAgentData = new ObservableCollection<GetAgentRelation_DisplayResult>(_u.wLst);
            } else {
                RelateAgentData = null;
            }
        }

        private async void Load_RelateAgent_OtherData(string pAgentCodeIn) {
            GetAgentRelation_DisplayRp _u = await GetAgentRelation_Display(pAgentCodeIn, 'Y');

            if (_u.wRecordCount > 0) {
                RelateAgent_OtherData = new ObservableCollection<GetAgentRelation_DisplayResult>(_u.wLst);
            } else {
                RelateAgent_OtherData = null;
            }
        }
        #endregion

        #region 還款記錄
        private void Load_ReturnInfo(string pAgentCodeIn) {
            //Load_AgentSummary_CreditInfo_V2(pAgentCodeIn);
            Load_AgentSummary_CreditInfo_V3(pAgentCodeIn);

            Load_CreditControlContract(pAgentCodeIn);
            Load_Document(pAgentCodeIn);
            Load_CreditControlAppointment(pAgentCodeIn);
            Load_CreditMarker(pAgentCodeIn);
        }
        #endregion

        #region 批額資料
        private void Load_CreditInfo(string pAgentCodeIn) {
            //Load_AgentSummary_CreditInfo_V2(pAgentCodeIn);
            Load_AgentSummary_CreditInfo_V3(pAgentCodeIn);
            Load_CreditControlContract(pAgentCodeIn);
            Load_Document(pAgentCodeIn);
            Load_CreditControlAppointment(pAgentCodeIn);
            //Load_CreditMarker(pAgentCodeIn);
        }

        //private async void Load_AgentSummary_CreditInfo_V2(string pAgentCodeIn) {
        //    IsCreditStatusBusy = true;
        //    try {
        //        if (string.IsNullOrEmpty(pAgentCodeIn))
        //            return;

        //        GetAgentSummaryCredit_UpLvl_Dtl_V2Rt _pRt = new GetAgentSummaryCredit_UpLvl_Dtl_V2Rt() { pAgentCodeIn = pAgentCodeIn, pIsUpAgent = 'Y', pCreditType = 'A' };

        //        GetAgentSummaryCredit_UpLvl_V2Rp _u = await GetAgentSummaryCredit_UpLvl_V2Async(_pRt);

        //        AgentSummaryCredit_Summary_UpLv_V2 = new ObservableCollection<GetAgentSummaryCredit_UpLvl_V2Result>(_u.wLst);

        //        decimal _outstanding_OD_Sum = 0;
        //        _outstanding_OD_Sum = AgentSummaryCredit_Summary_UpLv_V2.Where(x => x.wAgentCodeIn == pAgentCodeIn).FirstOrDefault().wRealOutstanding_OD_Sum;
        //        if (_outstanding_OD_Sum == 0) {
        //            ContactDtlResult.wAppointmentDate = null;
        //            ContactDtlResult.wAppointmentDay = 0;
        //            ContactDtlResult.wAppointmentStatus = "NONE";
        //        }

        //    } catch (Exception) {
        //        AgentSummaryCredit_Summary_UpLv_V2 = null;
        //        ShowMessage(DialogType.Error, Lang.global_msgError);
        //    } finally {
        //        IsCreditStatusBusy = false;
        //    }
        //}

        private async void Load_AgentSummary_CreditInfo_V3(string pAgentCodeIn, string currencyCode = "HKD") {
            IsCreditStatusBusy = true;
            try {
                if (string.IsNullOrEmpty(pAgentCodeIn))
                    return;

                GetAgentSummaryCredit_UpLvl_Dtl_V3Rt _pRt = new GetAgentSummaryCredit_UpLvl_Dtl_V3Rt() { pAgentCodeIn = pAgentCodeIn, pIsUpAgent = 'Y', pCreditType = 'A', pCurrCode = currencyCode };

                GetAgentSummaryCredit_UpLvl_V3Rp _u = await GetAgentSummaryCredit_UpLvl_V3Async(_pRt);

                AgentSummaryCredit_Summary_UpLv_V3 = new ObservableCollection<GetAgentSummaryCredit_UpLvl_V3Result>(_u.wLst);

                decimal _outstanding_OD_Sum = 0;
                if (AgentSummaryCredit_Summary_UpLv_V3.Count > 0)
                    _outstanding_OD_Sum = AgentSummaryCredit_Summary_UpLv_V3.Where(x => x.wAgentCodeIn == pAgentCodeIn).FirstOrDefault().wRealOutstanding_OD_Sum;
                if (_outstanding_OD_Sum == 0) {
                    ContactDtlResult.wAppointmentDate = null;
                    ContactDtlResult.wAppointmentDay = 0;
                    ContactDtlResult.wAppointmentStatus = "NONE";
                }

            } catch (Exception) {
                AgentSummaryCredit_Summary_UpLv_V3 = null;
                ShowMessage(DialogType.Error, Lang.global_msgError);
            } finally {
                IsCreditStatusBusy = false;
            }
        }




        public async void Load_CreditControlContract(string pAgentCodeIn) {
            GetCreditControlContact_ByAgentCodeInRp _u = await _repository.GetCreditControlContact_ByAgentCodeInAsync(new GetCreditControlContact_ByAgentCodeInRt() { pAgentCodeIn = pAgentCodeIn });

            if (_u.msg == "OK" && _u.wLst != null) {
                ContactDtlResult = _u.wLst;

                OldAppointmentStatus = ContactDtlResult.wAppointmentStatus;
                OldAppointmentDate = ContactDtlResult.wAppointmentDate;
                OldAppointmentDay = ContactDtlResult.wAppointmentDay;

            } else {
                ContactDtlResult = new GetCreditControlContact_ByAgentCodeInResult() {
                    RowID = -1,
                    wSeq = "",
                    wCompNo = LoginInfo.wCompNo,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wCurDateTime = Share.Utils.Now,
                    wDate = Share.Utils.Now,
                    wShift = (LoginInfo.wInputShift ?? "").FirstOrDefault(),
                    wPeriodCodeIn = "",
                    wAgentCodeIn = pAgentCodeIn,
                    wContactPersonRID = -1,
                    wRefNo = "",
                    wType = "PHONE",
                    wCallNo = null,
                    wLocation = null,
                    wContactDate = DateTime.Now.Date,
                    wIOURefNo = string.Empty,
                    wResponse = string.Empty,
                    wSolution = string.Empty,
                    wRemark = string.Empty,
                    wFollowDateTime = null,
                    wAppointmentDate = null,
                    wSolutionExpDate = null,
                    wStatus = 'A',
                    wIOUOutstanding = 0,
                    wIOUOutstandingF = 0,
                    wIOUOutstandingY = 0,
                    wIOUOverdue = 0,
                    wPenalty = 0,
                    wAppointmentStatus = "INPROGRESS",
                    wSolutionExtDay = 0,
                    wResponseStatus = "ReceiveCall",
                    wExpContactDate = null,
                    wCannotContactDate = null,
                    wAppointmentDay = 0,
                    wIsNotice = '0',
                    wIsSolution = '0',
                    wIsFailSolution = '0',
                    wIsCreditContract = '0',
                    wIsCashCheckNotice = '0',
                    wIsCheckNotice = '0',
                    wIsPromissoryNote = '0',
                    wIsCheck = '0',
                    wLastNoticeDate = null
                };
            }
        }

        public async void Load_Document(string pAgentCodeIn) {
            IsCreditDocBusy = true;
            try {
                GetCreditControlAgentDocumentRp _u = await _repository.GetCreditControlAgentDocumentAsync(new GetCreditControlAgentDocumentRt() { pAgentCodeIn = pAgentCodeIn, bPageNum = _UcPagerVM_Doc.PageNum, bPageSize = _UcPagerVM_Doc.PageSize });

                if (_u.wRecordCount > 0) {
                    DocumentData = new ObservableCollection<GetCreditControlAgentDocumentResult>(_u.wLst);
                    _UcPagerVM_Doc.RecordCount = DocumentData.FirstOrDefault().wRecordCount ?? 0;
                } else {
                    DocumentData = null;
                }
            } catch (Exception) {
                DocumentData = null;
                ShowMessage(DialogType.Error, Lang.global_msgError);
            } finally {
                IsCreditDocBusy = false;
            }
        }

        public async void Load_CreditControlAppointment(string pAgentCodeIn) {
            IsCreditAppointmentBusy = true;
            try {
                GetCreditControlAppointmentRp _u = await _repository.GetCreditControlAppointmentAsync(new GetCreditControlAppointmentRt() { pAgentCodeIn = pAgentCodeIn, bPageNum = _UcPagerVM_Appointment.PageNum, bPageSize = _UcPagerVM_Appointment.PageSize });

                if (_u.wRecordCount > 0) {
                    CreditAppointmentData = new ObservableCollection<GetCreditControlAppointmentResult>(_u.wLst);
                    _UcPagerVM_Appointment.RecordCount = CreditAppointmentData.FirstOrDefault().wRecordCount ?? 0;
                } else {
                    CreditAppointmentData = null;
                }
            } catch (Exception) {
                CreditAppointmentData = null;
                ShowMessage(DialogType.Error, Lang.global_msgError);
            } finally {
                IsCreditAppointmentBusy = false;
            }
        }

        private void Load_CreditMarker(string pAgentCodeIn) {
            //UcCreditTabItemVM_Marker.Load_AgentContactDetail(pAgentCodeIn, CreditTabItemVisType.MarkerC);
            UcCreditTabItemVM_MarkerC.Load_AgentContactDetail(pAgentCodeIn, CreditTabItemVisType.MarkerC);
            UcCreditTabItemVM_MarkerM.Load_AgentContactDetail(pAgentCodeIn, CreditTabItemVisType.MarkerM);
            UcCreditTabItemVM_MarkerT.Load_AgentContactDetail(pAgentCodeIn, CreditTabItemVisType.MarkerT);
        }
        #endregion

        #region 聯絡資料
        private void Load_AgentContactDetail(string pAgentCodeIn) {
            UcCreditTabItemVM.Load_AgentContactDetail(pAgentCodeIn, CreditTabItemVisType.Other);
        }

        private void _UcCreditTabItemVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "ItemLabel":
                    Set_Label(UcCreditTabItemVM.ItemLabel);
                    break;

                case "SolutionExpDate":
                    wSolutionExpDate = UcCreditTabItemVM.SolutionExpDate;
                    break;
                case "AgentCreateDateStr":
                    ReturnMarkerInfoAgentCreateDate = UcCreditTabItemVM_MarkerC.AgentCreateDateStr;
                    break;
                case "wReturMarkerSUM":
                    ReturnMarkerInfoString = UcCreditTabItemVM_MarkerC.MarkerTabTypeC_Header + "  ";
                    ReturnMarkerInfoString = ReturnMarkerInfoString + Lang.wOverdueReturn + UcCreditTabItemVM_MarkerC.wReturMarkerSUM_C + "  ";
                    ReturnMarkerInfoString = ReturnMarkerInfoString + Lang.txtReturnPenalty + UcCreditTabItemVM_MarkerC.wReturnPenaltySUM_C;
                    //ReturnMarkerInfoString = UcCreditTabItemVM_MarkerC.wReturMarkerSUM_C == "" ? ReturnMarkerInfoString + Lang.wOverdueReturn + "0" + Lang.global_txtTenk + "  " :
                    //                            ReturnMarkerInfoString + Lang.wOverdueReturn + UcCreditTabItemVM_MarkerC.wReturMarkerSUM_C + "  ";
                    //ReturnMarkerInfoString = UcCreditTabItemVM_MarkerC.wReturnPenaltySUM_C == "" ? ReturnMarkerInfoString + Lang.txtReturnPenalty + "0" + Lang.global_txtTenk + "  " :
                    //                            ReturnMarkerInfoString + Lang.txtReturnPenalty + UcCreditTabItemVM_MarkerC.wReturnPenaltySUM_C;
                    break;
            }
        }
        #endregion

        #region 數據分析
        private void Load_DataAnalysis(string pAgentCodeIn) {
            IsDataAnalysisStatusBusy = true;
            try {
                // 借貸追蹤
                AgentSummaryIOUTrace(pAgentCodeIn);
                // 轉碼分析
                Load_RollingChart(pAgentCodeIn);
                // 還款分析
                ReturnMarkerAnalysis(pAgentCodeIn);
                // 簽碼及批額分析
                Load_MarkerAnalysis(pAgentCodeIn);
                // 約見分析
                Load_AppointmentAnalysis(pAgentCodeIn);
                // 聯絡分析
                Load_ContactAnalysis(pAgentCodeIn);
            } finally {
                IsDataAnalysisStatusBusy = false;
            }
        }

        #region 借貸追蹤
        private void AgentSummaryIOUTrace(string pAgentCodeIn) {
            Load_AllIOUTrace(pAgentCodeIn);
            Load_CustWinLossTran(pAgentCodeIn);
        }

        #region IOU
        private void _AllIOUTrace_UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    Load_AllIOUTrace();
                    break;
            }
        }
        private void Load_AllIOUTrace() {
            if (CreditControlAgent == null)
                return;

            try {
                IsDataAnalysisStatusBusy = true;
                Load_AllIOUTrace(CreditControlAgent.wAgentCodeIn);
            } finally {
                IsDataAnalysisStatusBusy = false;
            }
        }

        private async void Load_AllIOUTrace(string pAgentCodeIn) {
            try {
                string _agentCodeIn = pAgentCodeIn;
                string _includeTraceType = "";
                _includeTraceType = ((SelectedIOUTraceIncl_IOU) ? "|IOU|" : "") +
                                    ((SelectedIOUTraceIncl_CashIOU) ? "|CIOU|" : "") +
                                    ((SelectedIOUTraceIncl_Operate) ? "|Y|" : "") +
                                    ((SelectedIOUTraceIncl_Foreign) ? "|F|" : "");
                DateTime? _startDate = DateTime.Today;
                if (CreditControlPeriodType == "ALL") {
                    _startDate = null;
                } else if (CreditControlPeriodType == "WEEK" || string.IsNullOrEmpty(CreditControlPeriodType)) {
                    _startDate = DateTime.Today.AddDays(-7).Date;
                } else if (CreditControlPeriodType == "MONTH") {
                    _startDate = DateTime.Today.AddMonths(-1).Date;
                } else if (CreditControlPeriodType == "YEAR") {
                    _startDate = DateTime.Today.AddYears(-1).Date;
                } else {
                    _startDate = null;
                }

                GetCreditControl_AllIOUTraceRp _allIOUTraceRp = await _repository.GetCreditControl_AllIOUTraceAsync(new GetCreditControl_AllIOUTraceRt() {
                    pAgentCodeIn = pAgentCodeIn,
                    pDnAgentCodeIn = "",
                    pShow2ndShareIOU = "N",
                    pStartDateTime = _startDate,
                    pIncludeTraceType = _includeTraceType,
                    bSort = _AllIOUTrace_UcPagerVM.SortParam,
                    bPageNum = _AllIOUTrace_UcPagerVM.PageNum,
                    bPageSize = _AllIOUTrace_UcPagerVM.PageSize
                });

                AllIOUTraceDataList = new ObservableCollection<GetCreditControl_AllIOUTraceResult>(_allIOUTraceRp.wLst);
                _AllIOUTrace_UcPagerVM.RecordCount = AllIOUTraceDataList.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
            } catch (Exception) {
                ShowMessage(DialogType.Error, Lang.global_msgError);
            }
        }
        #endregion

        #region 最近輸贏數翻頁        
        private void _LastWinLoss_UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    Load_CustWinLossTran();
                    break;
            }
        }

        private void Load_CustWinLossTran() {
            if (CreditControlAgent == null)
                return;

            try {
                IsDataAnalysisStatusBusy = true;
                Load_CustWinLossTran(CreditControlAgent.wAgentCodeIn);
            } finally {
                IsDataAnalysisStatusBusy = false;
            }
        }

        private async void Load_CustWinLossTran(string pAgentCodeIn) {
            try {
                DateTime? _startDate = DateTime.Today;
                if (CustWinLossPeriodType == "ALL") {
                    _startDate = null;
                } else if (CustWinLossPeriodType == "WEEK" || string.IsNullOrEmpty(CustWinLossPeriodType)) {
                    _startDate = DateTime.Today.AddDays(-7).Date;
                } else if (CustWinLossPeriodType == "MONTH") {
                    _startDate = DateTime.Today.AddMonths(-1).Date;
                } else if (CustWinLossPeriodType == "YEAR") {
                    _startDate = DateTime.Today.AddYears(-1).Date;
                } else {
                    _startDate = null;
                }

                GetCreditControlCustWinLossTranListRp _custWinLossTranRp = await _repository.GetCreditControlCustWinLossTranListAsync(new GetCreditControlCustWinLossTranListRt() {
                    pAgentCodeIn = pAgentCodeIn,
                    pStartDate = _startDate,
                    pEndDate = null,
                    pPlayType = CustWinLossPlayType,
                    pChipType = CustWinLossChipType,
                    pLineGrp = Share.Global.LoginInfo.wLineGrp,
                    pIncludeDownLine = IsShowOnly == true ? 'N' : 'Y',
                    bSort = _LastWinLoss_UcPagerVM.SortParam,
                    bPageNum = _LastWinLoss_UcPagerVM.PageNum,
                    bPageSize = _LastWinLoss_UcPagerVM.PageSize
                });

                if (_custWinLossTranRp != null && _custWinLossTranRp.wLst != null && _custWinLossTranRp.wLst.Count() > 0) {
                    _LastWinLoss_UcPagerVM.RecordCount = _custWinLossTranRp.wLst.Select(s => s.wCnt).FirstOrDefault() ?? 0;
                } else {
                    _LastWinLoss_UcPagerVM.RecordCount = 0;
                }

                CustWinLossTranDataList = new ObservableCollection<GetCreditControlCustWinLossTranListResult>(_custWinLossTranRp.wLst);
                wTotalWinLoss = Func.GetValueByBase(CustWinLossTranDataList.Sum(e => e.wWinLossHKD) ?? 0).ToString(ConstantString.STR_AMT_FORMAT) + Lang.global_txtTenk;
            } catch (Exception) {
                ShowMessage(DialogType.Error, Lang.global_msgError);
            }
        }
        #endregion 最近輸贏數翻頁
        #endregion

        #region 還款分析
        private void ReturnMarkerAnalysis(string pAgentCodeIn) {
            Load_MarkerReturnChart(pAgentCodeIn);
            Load_MarkerReturnDtlChart(pAgentCodeIn);
        }

        private void Load_MarkerReturnChart() {
            if (CreditControlAgent == null)
                return;

            IsDataAnalysisStatusBusy = true;
            try {
                Load_MarkerReturnChart(CreditControlAgent.wAgentCodeIn);
            } finally {
                IsDataAnalysisStatusBusy = false;
            }
        }

        private async void Load_MarkerReturnChart(string pAgentCodeIn) {
            try {
                GetCreditControlMarkerReturnChartRp _u = await _repository.GetCreditControlMarkerReturnChartAsync(new GetCreditControlMarkerReturnChartRt() { pAgentCodeIn = pAgentCodeIn, pYear = UcDateReturnYearVM.wYear, pType = MarkerReturnItem });
                ReturnColumnNotExpired = null;
                ReturnColumnExpired = null;
                ReturnColumnPenalty = null;
                ReturnColumnAll = null;
                VisMarkerReturnChart = Visibility.Collapsed;

                MarkerReturnTypeC = Lang.global_msgNoRecord;
                if (_u.wRecordCount > 0) {
                    MarkerReturnTypeC = Lang.txtMarkerReturnTypeC;
                    List<KeyValuePair<string, decimal>> _returnColumnNotExpiredList = new List<KeyValuePair<string, decimal>>();
                    List<KeyValuePair<string, decimal>> _returnColumnExpiredList = new List<KeyValuePair<string, decimal>>();
                    List<KeyValuePair<string, decimal>> _returnColumnPenaltyList = new List<KeyValuePair<string, decimal>>();
                    List<KeyValuePair<string, decimal>> _returnColumnAllList = new List<KeyValuePair<string, decimal>>();
                    List<GetCreditControlMarkerReturnChartResult> _List = new ObservableCollection<GetCreditControlMarkerReturnChartResult>(_u.wLst).ToList();
                    MarkerReturnChartData = _List;
                    foreach (GetCreditControlMarkerReturnChartResult _data in _List.OrderBy(q => q.wYearMth)) {
                        _returnColumnNotExpiredList.Add(new KeyValuePair<string, decimal>(_data.wYearMth, Func.GetValueByBase(Convert.ToInt32((_data.wNonExpireOutStanding ?? 0)))));
                        _returnColumnExpiredList.Add(new KeyValuePair<string, decimal>(_data.wYearMth, Func.GetValueByBase(Convert.ToInt32((_data.wExpireOutStanding ?? 0)))));
                        _returnColumnPenaltyList.Add(new KeyValuePair<string, decimal>(_data.wYearMth, Func.GetValueByBase(Convert.ToInt32((_data.wPenalty ?? 0)))));
                        _returnColumnAllList.Add(new KeyValuePair<string, decimal>(_data.wYearMth, Func.GetValueByBase((Convert.ToInt32(_data.wOutStanding ?? 0)))));
                    }
                    ReturnColumnNotExpired = _returnColumnNotExpiredList;
                    ReturnColumnExpired = _returnColumnExpiredList;
                    ReturnColumnPenalty = _returnColumnPenaltyList;
                    ReturnColumnAll = _returnColumnAllList;

                    VisMarkerReturnChart = Visibility.Visible;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError);
            }
        }

        private void Load_MarkerReturnDtlChart() {
            if (CreditControlAgent == null)
                return;

            try {
                Load_MarkerReturnDtlChart(CreditControlAgent.wAgentCodeIn);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError);
            }
        }

        private async void Load_MarkerReturnDtlChart(string pAgnetCodeIn) {

            try {
                GetCreditControlMarkerReturnProportionChartRp _u = await _repository.GetCreditControlMarkerReturnProportionChartAsync(new GetCreditControlMarkerReturnProportionChartRt() { pAgentCodeIn = pAgnetCodeIn, pYearMth = UcDateReturnYearMthVM.wYearMth, pType = MarkerReturnDtlItem });

                if (_u.wRecordCount > 0) {
                    List<KeyValuePair<string, decimal>> _markerReturnProportionList = new List<KeyValuePair<string, decimal>>();

                    GetCreditControlMarkerReturnProportionChartResult _data = new ObservableCollection<GetCreditControlMarkerReturnProportionChartResult>(_u.wLst).FirstOrDefault();
                    decimal _totalCount = _data.wNonExpireCount ?? 0 + _data.wExpireCount ?? 0;
                    _totalCount = _totalCount == 0 ? 1 : _totalCount;

                    _markerReturnProportionList.Add(new KeyValuePair<string, decimal>(Lang.global_txtNotExpired + " " + (Convert.ToDouble(_data.wNonExpireCount) / Convert.ToDouble(_totalCount) * 100).ToString("#0.###") + "%", Convert.ToInt32(_data.wNonExpireCount)));
                    _markerReturnProportionList.Add(new KeyValuePair<string, decimal>(Lang.wOverdue + " " + (Convert.ToDouble(_data.wExpireCount) / Convert.ToDouble(_totalCount) * 100).ToString("#0.###") + "%", Convert.ToInt32(_data.wExpireCount)));
                    MarkerReturnProportion = _markerReturnProportionList;
                }

                GetCreditControlMarkerReturnExpireDtlProportionChartRp _uDtl = await _repository.GetCreditControlMarkerReturnExpireDtlProportionChartAsync(new GetCreditControlMarkerReturnExpireDtlProportionChartRt() { pAgentCodeIn = pAgnetCodeIn, pYearMth = UcDateReturnYearMthVM.wYearMth, pType = MarkerReturnDtlItem });

                if (_u.wRecordCount > 0) {
                    List<KeyValuePair<string, decimal>> _markerReturnProportionDtlList = new List<KeyValuePair<string, decimal>>();
                    GetCreditControlMarkerReturnExpireDtlProportionChartResult _dataDtl = new ObservableCollection<GetCreditControlMarkerReturnExpireDtlProportionChartResult>(_uDtl.wLst).FirstOrDefault();
                    decimal _ReturnCount = _dataDtl.wOneToThirty ?? 0 + _dataDtl.wThirtyoneToSixty ?? 0 + _dataDtl.wSixtyoneToNinety ?? 0 + _dataDtl.wSixtyoneToNinety ?? 0 + _dataDtl.wNinety ?? 0;
                    _ReturnCount = _ReturnCount == 0 ? 1 : _ReturnCount;

                    _markerReturnProportionDtlList.Add(new KeyValuePair<string, decimal>(Lang.wOneToThirty + (Convert.ToDouble(_dataDtl.wOneToThirty) / Convert.ToDouble(_ReturnCount) * 100.0).ToString("#0.###") + "%", Convert.ToInt32(_dataDtl.wOneToThirty)));
                    _markerReturnProportionDtlList.Add(new KeyValuePair<string, decimal>(Lang.wThirtyoneToSixty + (Convert.ToDouble(_dataDtl.wThirtyoneToSixty) / Convert.ToDouble(_ReturnCount) * 100.0).ToString("#0.###") + "%", Convert.ToInt32(_dataDtl.wThirtyoneToSixty)));
                    _markerReturnProportionDtlList.Add(new KeyValuePair<string, decimal>(Lang.wSixtyoneToNinety + (Convert.ToDouble(_dataDtl.wSixtyoneToNinety) / Convert.ToDouble(_ReturnCount) * 100.0).ToString("#0.###") + "%", Convert.ToInt32(_dataDtl.wSixtyoneToNinety)));
                    _markerReturnProportionDtlList.Add(new KeyValuePair<string, decimal>(Lang.wNinety + (Convert.ToDouble(_dataDtl.wNinety) / Convert.ToDouble(_ReturnCount) * 100.0).ToString("#0.###") + "%", Convert.ToInt32(_dataDtl.wNinety)));
                    MarkerReturnProportionDtl = _markerReturnProportionDtlList;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError);
            }
        }
        #endregion

        #region 簽碼及批額分析
        private void Load_MarkerAnalysis(string pAgentCodeIn) {
            Load_MarkerAnalysisData(pAgentCodeIn);
            Load_MarkerAnalysisChart(pAgentCodeIn);
            Load_MaxCreditMarker(pAgentCodeIn);
            Load_OverCreditMarker(pAgentCodeIn);
        }

        private void Load_MarkerAnalysisChart() {
            if (CreditControlAgent == null)
                return;

            IsDataAnalysisStatusBusy = true;
            try {
                Load_MarkerAnalysisChart(CreditControlAgent.wAgentCodeIn);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError);
            } finally {
                IsDataAnalysisStatusBusy = false;
            }
        }

        private async void Load_MarkerAnalysisChart(string pAgentCodeIn) {
            try {
                GetCreditControlMarkerAnalysisChartRp _u = await _repository.GetCreditControlMarkerAnalysisChartAsync(new GetCreditControlMarkerAnalysisChartRt() { pAgentCodeIn = pAgentCodeIn, pYear = UcDateMarkerAnalysisYearVM.wYear });
                ReturnColumnMarkerAnalysis = null;

                MarkerAnalysisType = Lang.global_msgNoRecord;
                if (_u.wRecordCount > 0) {
                    MarkerAnalysisType = Lang.txtTotalMarkerAmt;
                    List<KeyValuePair<string, decimal>> _returnColumnMarkerAnalysisList = new List<KeyValuePair<string, decimal>>();
                    List<GetCreditControlMarkerAnalysisChartResult> _List = new ObservableCollection<GetCreditControlMarkerAnalysisChartResult>(_u.wLst).ToList();
                    foreach (GetCreditControlMarkerAnalysisChartResult _data in _List.OrderBy(q => q.wYearMth)) {
                        _returnColumnMarkerAnalysisList.Add(new KeyValuePair<string, decimal>(_data.wYearMth, Func.GetValueByBase(Convert.ToInt32((_data.wAmount ?? 0)))));
                    }
                    ReturnColumnMarkerAnalysis = _returnColumnMarkerAnalysisList;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError);
            }
        }

        private async void Load_MarkerAnalysisData(string pAgentCodeIn) {
            try {
                GetCreditControlMarkerAnalysisRp _u = await _repository.GetCreditControlMarkerAnalysisAsync(new GetCreditControlMarkerAnalysisRt() { pAgentCodeIn = pAgentCodeIn });

                if (_u.wRecordCount > 0) {
                    GetCreditControlMarkerAnalysisResult _Analysis = new ObservableCollection<GetCreditControlMarkerAnalysisResult>(_u.wLst).FirstOrDefault();
                    decimal _markerCount = (_Analysis.wMarkerCount == 0 ? 1 : _Analysis.wMarkerCount ?? 1);

                    MarkerAnalysis = new CreaditMarkerAnalysis {
                        wExpireCount = _Analysis.wExpireCount ?? 0,
                        wLstThreeMthExpireCount = _Analysis.wLstThreeMthExpireCount ?? 0,
                        wExpireProportion = (((_Analysis.wExpireCount ?? 0) / _markerCount) * 100).ToString("#0.###"),
                        wLstThreeMthProportion = (((_Analysis.wLstThreeMthExpireCount ?? 0) / _markerCount) * 100).ToString("#0.###"),
                        wAvgExpireDayProportion = ((_Analysis.wExpireDay ?? 0) / _markerCount).ToString("#0.###"),
                        wAvgLstThreeMthDayProportion = ((_Analysis.wLstThreeMthExpireDay ?? 0) / (_Analysis.wLstThreeMthMarkerCount == 0 ? 1 : _Analysis.wLstThreeMthMarkerCount ?? 1)).ToString("#0.###"),
                        wAvgExpireAmtProportion = (((_Analysis.wExpireAmt ?? 0) / (_Analysis.wTtlAmt == 0 ? 1 : _Analysis.wTtlAmt ?? 1)) * 100).ToString("#0.###"),
                        wAvgLstThreeMthAntProportion = (((_Analysis.wLstThreeExpireAmt ?? 0) / (_Analysis.wLstThreeMthTtlAmt == 0 ? 1 : _Analysis.wLstThreeMthTtlAmt ?? 1)) * 100).ToString("#0.###"),
                        wMixExpireDay = _Analysis.wMixExpireDay ?? 0,
                        wLstThreeMixExpireDay = _Analysis.wLstThreeMixExpireDay ?? 0,
                        wLstMarkerDay = _Analysis.wLstMarkerDay ?? 0,
                        wLstMarkerDate = _Analysis.wLstMarkerDate ?? DateTime.Now,
                        wLstMarkerCurrCode = _Analysis.wLstMarkerCurrCode ?? "HKD",
                        wLstMarkerAmt = _Analysis.wLstMarkerAmt ?? 0
                    };
                } else {
                    MarkerAnalysis = null;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError);
            }
        }

        private async void Load_MaxCreditMarker(string pAgentCodeIn) {
            GetCreditControlMaxCreditMarkerRp _u = await _repository.GetCreditControlMaxCreditMarkerAsync(new GetCreditControlMaxCreditMarkerRt() { pAgentCodeIn = pAgentCodeIn });

            if (_u.wRecordCount > 0) {
                MaxCreditMarkerData = new ObservableCollection<GetCreditControlMaxCreditMarkerResult>(_u.wLst);
            } else {
                MaxCreditMarkerData = null;
            }
        }

        private async void Load_OverCreditMarker(string pAgentCodeIn) {
            GetCreditControlOverCreditMarkerRp _u = await _repository.GetCreditControlOverCreditMarkerAsync(new GetCreditControlOverCreditMarkerRt() { pAgentCodeIn = pAgentCodeIn });

            if (_u.wRecordCount > 0) {
                OverCreditMarkerData = new ObservableCollection<GetCreditControlOverCreditMarkerResult>(_u.wLst);
            } else {
                OverCreditMarkerData = null;
            }
        }
        #endregion 

        #region 轉碼分析
        private void Load_RollingChart() {
            if (CreditControlAgent == null)
                return;
            IsDataAnalysisStatusBusy = true;

            try {
                Load_RollingChart(CreditControlAgent.wAgentCodeIn);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError);
            } finally {
                IsDataAnalysisStatusBusy = false;
            }
        }

        private async void Load_RollingChart(string pAgentCodeIn) {

            try {
                GetCreditControlRollingChartRp _u = await _repository.GetCreditControlRollingChartAsync(new GetCreditControlRollingChartRt() { pAgentCodeIn = pAgentCodeIn, pYearMth = UcDateRollingYearMthVM.wYearMth, pCurrCode = UcCompAllStatusVM.wCurrCode, pLocation = UcCompAllStatusVM.wLocation });

                if (_u.wRecordCount > 0) {
                    List<KeyValuePair<string, decimal>> _RollingProportionList = new List<KeyValuePair<string, decimal>>();

                    GetCreditControlRollingChartResult _data = new ObservableCollection<GetCreditControlRollingChartResult>(_u.wLst).FirstOrDefault();

                    decimal _totalRoll = _data.wIOURoll + _data.wCIOURoll + _data.wCapitalRoll + _data.wCashRoll + _data.wMIOURoll;
                    _totalRoll = _totalRoll == 0 ? 1 : _totalRoll;

                    _RollingProportionList.Add(new KeyValuePair<string, decimal>(Lang.txtRollingIOU + " " + (Convert.ToDouble(_data.wIOURoll) / Convert.ToDouble(_totalRoll) * 100).ToString("#0.###") + "%", Convert.ToInt32(_data.wIOURoll)));
                    _RollingProportionList.Add(new KeyValuePair<string, decimal>(Lang.txtRollingCIOU + " " + (Convert.ToDouble(_data.wCIOURoll) / Convert.ToDouble(_totalRoll) * 100).ToString("#0.###") + "%", Convert.ToInt32(_data.wCIOURoll)));
                    _RollingProportionList.Add(new KeyValuePair<string, decimal>(Lang.txtRollingSO + " " + (Convert.ToDouble(_data.wCapitalRoll) / Convert.ToDouble(_totalRoll) * 100).ToString("#0.###") + "%", Convert.ToInt32(_data.wCapitalRoll)));
                    _RollingProportionList.Add(new KeyValuePair<string, decimal>(Lang.txtRollingWithCash + " " + (Convert.ToDouble(_data.wCashRoll) / Convert.ToDouble(_totalRoll) * 100).ToString("#0.###") + "%", Convert.ToInt32(_data.wCashRoll)));
                    _RollingProportionList.Add(new KeyValuePair<string, decimal>(Lang.txtRollingMIOU + " " + (Convert.ToDouble(_data.wMIOURoll) / Convert.ToDouble(_totalRoll) * 100).ToString("#0.###") + "%", Convert.ToInt32(_data.wMIOURoll)));
                    RollingProportion = _RollingProportionList;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError);
            }
        }
        #endregion

        #region 約見分析
        private async void Load_AppointmentAnalysis(string pAgentCodeIn) {
            GetCreditControlAppointmentAnalysisRp _u = await _repository.GetCreditControlAppointmentAnalysisAsync(new GetCreditControlAppointmentAnalysisRt() { pAgentCodeIn = pAgentCodeIn });

            if (_u.wRecordCount > 0) {
                AppointmentAnalysis = _u.wLst.FirstOrDefault();
            } else {
                AppointmentAnalysis = null;
            }

            GetCreditControlAppointmentAnalysisListRp _uLst = await _repository.GetCreditControlAppointmentAnalysisListAsync(new GetCreditControlAppointmentAnalysisListRt() { pAgentCodeIn = pAgentCodeIn });
            if (_u.wRecordCount > 0) {
                NoAppointmentLstData = new ObservableCollection<GetCreditControlAppointmentAnalysisListResult>(_uLst.wLst);
            } else {
                NoAppointmentLstData = null;
            }
        }
        #endregion

        #region 聯絡分析
        private void Load_ContactAnalysis(string pAgentCodeIn) {
            Load_NoResponseLst(pAgentCodeIn);
            Load_ResponseProportioChart(pAgentCodeIn);
        }

        private async void Load_NoResponseLst(string pAgentCodeIn) {
            GetCreditControlContactNoContactLstRp _u = await _repository.GetCreditControlContactNoContactLstAsync(new GetCreditControlContactNoContactLstRt() { pAgentCodeIn = pAgentCodeIn });

            if (_u.wRecordCount > 0) {
                NoResponseLstData = new ObservableCollection<GetCreditControlContactNoContactLstResult>(_u.wLst);
            } else {
                NoResponseLstData = null;
            }
        }

        private async void Load_ResponseProportioChart(string pAgentCodeIn) {
            try {
                GetCreditControlContactChartRp _u = await _repository.GetCreditControlContactChartAsync(new GetCreditControlContactChartRt() { pAgentCodeIn = pAgentCodeIn });

                if (_u.wRecordCount > 0) {
                    List<KeyValuePair<string, decimal>> _NoResponseProportionDtl = new List<KeyValuePair<string, decimal>>();
                    List<KeyValuePair<string, decimal>> _ResponseProportion = new List<KeyValuePair<string, decimal>>();
                    List<KeyValuePair<string, decimal>> _ResponseProportionDtl = new List<KeyValuePair<string, decimal>>();

                    GetCreditControlContactChartResult _data = new ObservableCollection<GetCreditControlContactChartResult>(_u.wLst).FirstOrDefault();
                    decimal _noResponseCount = _data.wNoReceiveCall ?? 0 + _data.wCannotConnect ?? 0 + _data.wShutDown ?? 0 + _data.wEmptyNo ?? 0 + _data.wVoiceMessage ?? 0;
                    _noResponseCount = _noResponseCount == 0 ? 1 : _noResponseCount;

                    //無回應類型比例
                    _NoResponseProportionDtl.Add(new KeyValuePair<string, decimal>(Lang.tNoReceiveCall + " " + (Convert.ToDouble(_data.wNoReceiveCall) / Convert.ToDouble(_noResponseCount) * 100.0).ToString("#0.###") + " % ", Convert.ToInt32(_data.wNoReceiveCall)));
                    _NoResponseProportionDtl.Add(new KeyValuePair<string, decimal>(Lang.tCannotConnect + " " + (Convert.ToDouble(_data.wCannotConnect) / Convert.ToDouble(_noResponseCount) * 100.0).ToString("#0.###") + " % ", Convert.ToInt32(_data.wCannotConnect)));
                    _NoResponseProportionDtl.Add(new KeyValuePair<string, decimal>(Lang.tShutDown + " " + (Convert.ToDouble(_data.wShutDown) / Convert.ToDouble(_noResponseCount) * 100.0).ToString("#0.###") + " % ", Convert.ToInt32(_data.wShutDown)));
                    _NoResponseProportionDtl.Add(new KeyValuePair<string, decimal>(Lang.tEmptyNo + " " + (Convert.ToDouble(_data.wEmptyNo) / Convert.ToDouble(_noResponseCount) * 100.0).ToString("#0.###") + " % ", Convert.ToInt32(_data.wEmptyNo)));
                    _NoResponseProportionDtl.Add(new KeyValuePair<string, decimal>(Lang.txtVoiceMessage + " " + (Convert.ToDouble(_data.wVoiceMessage) / Convert.ToDouble(_noResponseCount) * 100.0).ToString("#0.###") + " % ", Convert.ToInt32(_data.wEmptyNo)));


                    decimal _responseCount = _data.wTtlNoResponse ?? 0 + _data.wTtlResponse ?? 0;
                    _responseCount = _responseCount == 0 ? 1 : _responseCount;

                    //回應比例
                    _ResponseProportion.Add(new KeyValuePair<string, decimal>(Lang.txtCanContact + " " + (Convert.ToDouble(_data.wTtlResponse) / Convert.ToDouble(_responseCount) * 100.0).ToString("#0.###") + "%", Convert.ToInt32(_data.wTtlResponse)));
                    _ResponseProportion.Add(new KeyValuePair<string, decimal>(Lang.txtCannotContact + " " + (Convert.ToDouble(_data.wTtlNoResponse) / Convert.ToDouble(_responseCount) * 100.0).ToString("#0.###") + "%", Convert.ToInt32(_data.wTtlNoResponse)));


                    decimal _responseProportion = _data.wReceiveCall ?? 0 + _data.wTextReplay ?? 0 + _data.wOtherPplReceiveCall ?? 0;
                    _responseProportion = _responseProportion == 0 ? 1 : _responseProportion;

                    //有回應比例
                    _ResponseProportionDtl.Add(new KeyValuePair<string, decimal>(Lang.tReceiveCall + " " + (Convert.ToDouble(_data.wReceiveCall) / Convert.ToDouble(_responseProportion) * 100.0).ToString("#0.###") + "%", Convert.ToInt32(_data.wReceiveCall)));
                    _ResponseProportionDtl.Add(new KeyValuePair<string, decimal>(Lang.tOtherPplReceiveCall + " " + (Convert.ToDouble(_data.wTextReplay) / Convert.ToDouble(_responseProportion) * 100.0).ToString("#0.###") + "%", Convert.ToInt32(_data.wTextReplay)));
                    _ResponseProportionDtl.Add(new KeyValuePair<string, decimal>(Lang.txtTEXTREPLAY + " " + (Convert.ToDouble(_data.wOtherPplReceiveCall) / Convert.ToDouble(_responseProportion) * 100.0).ToString("#0.###") + "%", Convert.ToInt32(_data.wOtherPplReceiveCall)));

                    ResponseProportionDtl = _ResponseProportionDtl;
                    ResponseProportion = _ResponseProportion;
                    NoResponseProportionDtl = _NoResponseProportionDtl;
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError);
            }
        }
        #endregion
        #endregion

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            switch (pFunctionCd) {
                case ViewModelCode.CREDITCONTROL_APPOINTMENT:
                    if (pRtnType == PopupResultType.Success) {
                        Load_CreditControlAppointment(CreditControlAgent.wAgentCodeIn);
                    }
                    break;

                case ViewModelCode.CREDITCONTROL_CONTACT:
                case ViewModelCode.CREDITCONTROLLSTV2:
                    if (pRtnType == PopupResultType.Success) {
                        //介面有RECORD
                        if (CreditControlAgent != null) {
                            //相同AGENT
                            if (CreditControlAgent.wAgentCodeIn == ((ModelBase)pRtn).bAgentCodeIn) {
                                UcCreditTabItemVM.Load_ContactHistory(((ModelBase)pRtn).bAgentCodeIn);
                            }
                        }
                    }
                    break;
                case ViewModelCode.CREDITCONTROL_PENALTYPROBLEM:
                    if (pRtnType == PopupResultType.Success) {
                        //介面有RECORD
                        if (CreditControlAgent != null) {
                            //相同AGENT
                            if (CreditControlAgent.wAgentCodeIn == ((ModelBase)pRtn).bAgentCodeIn) {
                                UcCreditTabItemVM.Load_PenaltyProblemHistory(((ModelBase)pRtn).bAgentCodeIn);
                            }
                        }
                    }
                    break;
                case ViewModelCode.CREDITCONTROL_NOTICE:
                    if (pRtnType == PopupResultType.Success) {
                        //介面有RECORD
                        if (CreditControlAgent != null) {
                            //相同AGENT
                            if (CreditControlAgent.wAgentCodeIn == ((ModelBase)pRtn).bAgentCodeIn) {
                                UcCreditTabItemVM.Load_NoticeHistory(((ModelBase)pRtn).bAgentCodeIn);
                            }
                        }
                    }
                    break;
                case ViewModelCode.CREDITCONTROL_ASSESS:
                    if (pRtnType == PopupResultType.Success) {
                        //介面有RECORD
                        if (CreditControlAgent != null) {
                            //相同AGENT
                            if (CreditControlAgent.wAgentCodeIn == ((ModelBase)pRtn).bAgentCodeIn) {
                                //Refresh_Agent(((ModelBase)pRtn).bAgentCodeIn);
                                UcCreditTabItemVM.Load_Assess(((ModelBase)pRtn).bAgentCodeIn);
                            }
                        }
                    }
                    break;
                case "POPUPREMARK":
                    if (pRtnType == PopupResultType.Success) {
                        Load_Document(CreditControlAgent.wAgentCodeIn);
                    }
                    break;
                case "POPUPUPLOADFILE":
                    if (pRtnType == PopupResultType.Success) {
                        Load_Document(CreditControlAgent.wAgentCodeIn);
                    }
                    break;
                case ViewModelCode.CREDITCONTROL_DOC:
                    IsCreditStatusBusy = true;
                    try {
                        Load_Document(CreditControlAgent.wAgentCodeIn);
                    } catch (Exception) {
                        ShowMessage(DialogType.Error, Lang.global_msgError);
                    } finally {
                        IsCreditStatusBusy = false;
                    }
                    break;
            }

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        public void Set_BookMark() {
            if (CreditControlAgent != null && CreditControlAgent.wIsBlackList == 'N') {
                RaisePropertyChanged("wIsBookmark");
            }
        }

        public void Set_Attention() {
            if (CreditControlAgent != null && CreditControlAgent.wIsBlackList == 'N') {
                RaisePropertyChanged("wIsAttention");
            }
        }

        public void Set_Group() {
            if (CreditControlAgent != null && CreditControlAgent.wIsBlackList == 'N') {
                RaisePropertyChanged("wIsGroup");
            }
        }

        public void SetDataBeforeSave() {
            if (ContactDtlResult.wAppointmentStatus == "SUCCESS" &&
                ContactDtlResult.wAppointmentStatus != OldAppointmentStatus)
                ContactDtlResult.wAppointmentDay += 1;
        }

        public void ResetDataAfterError() {
            ContactDtlResult.wAppointmentDay = OldAppointmentDay;
        }

        #region Pop Up
        private void Pop_Page(object pValue) {
            string _pPage = (pValue as object[])[0].ToString();
            string _pValue = "";
            object _pRecord = null;

            switch (_pPage) {
                case "PopupCreditAppointment":
                case "CCAssess":
                case "PenaltyProblem":
                case "Notice":
                case "PopCS_Amount":
                case "PopChipI_Amount":
                case "PopComm":
                case "AgentSummary":
                    //case "PopCS_CI_SO_Amount":
                    //case "PopCS_CI_CREDITAMT_Amount":
                    _pRecord = (pValue as object[]).Count() > 1 ? (pValue as object[])[1] : null;
                    break;

                default:
                    _pValue = (pValue as object[]).Count() > 1 ? (pValue as object[])[1].ToString() : "";
                    _pRecord = (pValue as object[]).Count() > 2 ? (pValue as object[])[2] : null;
                    break;
            }

            #region Define GridViewColumn
            var _GridView = new GridView();
            // Template
            //裏面綁定的是wAgentCode_Display
            GridViewColumn _Col_wAgentCode = new GridViewColumn { Header = Lang.global_txtAgent, CellTemplate = Application.Current.FindResource("Template_AgentCode") as DataTemplate };
            //裏面綁定的是wAgentCode
            GridViewColumn _Col_wRefNo = new GridViewColumn { Header = Lang.wRefNo, CellTemplate = Application.Current.FindResource("Template_IOURefNo") as DataTemplate };
            GridViewColumn _Col_wRemark = new GridViewColumn { Header = Lang.wRemark, CellTemplate = Application.Current.FindResource("Template_Remark") as DataTemplate };
            // Text
            GridViewColumn _Col_wCompName = new GridViewColumn { Header = Lang.wComp, DisplayMemberBinding = new Binding("wCompName") };
            GridViewColumn _Col_wCompCName = new GridViewColumn { Header = Lang.wComp, DisplayMemberBinding = new Binding("wCompCName") };
            GridViewColumn _Col_wCageCName = new GridViewColumn { Header = Lang.wComp, DisplayMemberBinding = new Binding("wCageCName") };
            GridViewColumn _Col_wAgentCName = new GridViewColumn { Header = Lang.global_txtCName, DisplayMemberBinding = new Binding("wAgentCName") };
            GridViewColumn _Col_wBorrower = new GridViewColumn { Header = Lang.global_txtBorrower, DisplayMemberBinding = new Binding("wBorrower") };
            GridViewColumn _Col_wUpdBy = new GridViewColumn { Header = Lang.wUpdBy, DisplayMemberBinding = new Binding("wUpdBy") };
            GridViewColumn _Col_wUpdByCName = new GridViewColumn { Header = Lang.wUpdBy, DisplayMemberBinding = new Binding("wUpdByCName") };
            GridViewColumn _Col_wRefNo_Text = new GridViewColumn { Header = Lang.wRefNo, DisplayMemberBinding = new Binding("wRefNo") };
            GridViewColumn _Col_wDepositor = new GridViewColumn { Header = Lang.wDepositor, DisplayMemberBinding = new Binding("wDepositor") };

            GridViewColumn _Col_wResponse = new GridViewColumn { Header = Lang.wResponse, DisplayMemberBinding = new Binding("wResponse") };
            GridViewColumn _Col_wSolution = new GridViewColumn { Header = Lang.wSolution, DisplayMemberBinding = new Binding("wSolution") };
            GridViewColumn _Col_wLabel_Display = new GridViewColumn { Header = Lang.wLabel, DisplayMemberBinding = new Binding("wLabel_Display") };
            GridViewColumn _Col_wCreditDay = new GridViewColumn { Header = Lang.txtNumOfDay, DisplayMemberBinding = new Binding("wCreditDay") };
            GridViewColumn _Col_wDaysPassed = new GridViewColumn { Header = Lang.wDaysPassed, DisplayMemberBinding = new Binding("wDaysPassed") };
            GridViewColumn _Col_iouAgentCode = new GridViewColumn { Header = Lang.txtiouAgentCode, DisplayMemberBinding = new Binding("wAgentCode_Display") };
            GridViewColumn _Col_iouAgentName = new GridViewColumn { Header = Lang.txtiouAgentName, DisplayMemberBinding = new Binding("wAgentCName") };
            GridViewColumn _Col_wFreezeAgentCode = new GridViewColumn { Header = Lang.global_txtAgent, DisplayMemberBinding = new Binding("wFreezeAgentCode") };
            GridViewColumn _Col_wFreezeAgentCName = new GridViewColumn { Header = Lang.global_txtCName, DisplayMemberBinding = new Binding("wFreezeAgentCName") };
            GridViewColumn _Col_wSite = new GridViewColumn { Header = Lang.txtArea, DisplayMemberBinding = new Binding("wSite") };
            GridViewColumn _Col_wYearMth = new GridViewColumn { Header = Lang.txtYearMth, DisplayMemberBinding = new Binding("wYearMth") };

            //DateTime
            GridViewColumn _Col_wCheckOutDateTime = new GridViewColumn { Header = Lang.txtIOUTime, DisplayMemberBinding = new Binding("wCheckOutDateTime") { StringFormat = ConstantString.STR_DATETIME } };
            GridViewColumn _Col_SettlementDate = new GridViewColumn { Header = Lang.txtSettlementDate, DisplayMemberBinding = new Binding("wCheckOutDateTime") { StringFormat = ConstantString.STR_DATETIME } };
            GridViewColumn _Col_wDate = new GridViewColumn { Header = Lang.global_txtInputDate, DisplayMemberBinding = new Binding("wDate") { StringFormat = ConstantString.STR_DATE } };
            GridViewColumn _Col_wCurDateTime = new GridViewColumn { Header = Lang.wCurDateTime, DisplayMemberBinding = new Binding("wCurDateTime") { StringFormat = ConstantString.STR_DATETIME } };
            GridViewColumn _Col_wContactDate = new GridViewColumn { Header = Lang.wContactDate, DisplayMemberBinding = new Binding("wContactDate") { StringFormat = ConstantString.STR_DATE } };
            GridViewColumn _Col_wSolutionExpDate = new GridViewColumn { Header = Lang.wSolutionExpDate, DisplayMemberBinding = new Binding("wSolutionExpDate") { StringFormat = ConstantString.STR_DATE } };
            GridViewColumn _Col_wInterestDate = new GridViewColumn { Header = Lang.wInterestDateTime, DisplayMemberBinding = new Binding("wInterestDate") { StringFormat = ConstantString.STR_DATE } };

            // Amount
            GridViewColumn _Col_wCapitalAmt = new GridViewColumn { Header = Lang.wCapitalAmt, DisplayMemberBinding = new Binding("wCapitalAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCapitalAmtHKD = new GridViewColumn { Header = Lang.wCapitalAmtHKD, DisplayMemberBinding = new Binding("wCapitalAmtRatedTo") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wForeignCapitalAmt = new GridViewColumn { Header = Lang.wForeignCapitalAmt, DisplayMemberBinding = new Binding("wForeignCapitalAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCreditAmt = new GridViewColumn { Header = Lang.wCreditAmt, DisplayMemberBinding = new Binding("wCreditAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCreditAmtHKD = new GridViewColumn { Header = Lang.wCreditAmtHKD, DisplayMemberBinding = new Binding("wCreditAmtHKD") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCapitalAmtRatedTo = new GridViewColumn { Header = Lang.txtCapitalAmtRatedTo10K, DisplayMemberBinding = new Binding("wCapitalAmtRatedTo") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCreditAmtRatedTo = new GridViewColumn { Header = Lang.wCreditAmtRatedTo, DisplayMemberBinding = new Binding("wCreditAmtRatedTo") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wAmount = new GridViewColumn { Header = Lang.txtIOU10k, DisplayMemberBinding = new Binding("wAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wPendingAmount = new GridViewColumn { Header = Lang.wPendingAmount, DisplayMemberBinding = new Binding("wOutstanding") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wFreezeAmt = new GridViewColumn { Header = Lang.wFreezeAmt, DisplayMemberBinding = new Binding("wOutstanding") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wConfrimInterestAmount = new GridViewColumn { Header = Lang.txtInterest, DisplayMemberBinding = new Binding("wConfrimInterestAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wConfrimPoint = new GridViewColumn { Header = Lang.wConfirmPoint, DisplayMemberBinding = new Binding("wConfrimPoint") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCashChip = new GridViewColumn { Header = Lang.wCashChip_Tenk, DisplayMemberBinding = new Binding("wCashChip") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };


            GridViewColumn _Col_wReturnPenalty = new GridViewColumn { Header = Lang.txtReturnPenalty, DisplayMemberBinding = new Binding("wPenalty") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wIOUOutstadningTTL = new GridViewColumn { Header = Lang.wTotalCreditDebit, DisplayMemberBinding = new Binding("wIOUOutstadningTTL") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wIOUOutstandingF = new GridViewColumn { Header = Lang.global_txtForeign, DisplayMemberBinding = new Binding("wIOUOutstandingF") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wIOUOutstandingY = new GridViewColumn { Header = Lang.global_txtOperate, DisplayMemberBinding = new Binding("wIOUOutstandingY") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wPenalty = new GridViewColumn { Header = Lang.wTotalPenalty, DisplayMemberBinding = new Binding("wPenalty") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            //Type
            GridViewColumn _Col_wCurrCode = new GridViewColumn { Header = Lang.global_txtCurrCode, DisplayMemberBinding = new Binding("wCurrCode") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.CurrCodeLst.Options } };
            GridViewColumn _Col_wToCurrCode = new GridViewColumn { Header = Lang.global_txtCurrCode, DisplayMemberBinding = new Binding("wToCurrCode") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.CurrCodeLst.Options } };
            GridViewColumn _Col_wTranType_Chip = new GridViewColumn { Header = Lang.wType, DisplayMemberBinding = new Binding("wTranType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.ChipTranTypeLst.Options } };
            GridViewColumn _Col_wContactMethod = new GridViewColumn { Header = Lang.wContactMethod, DisplayMemberBinding = new Binding("wType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.CreidtControlContactsV2TypeLst.Options } };
            GridViewColumn _Col_wAppointmentStatus = new GridViewColumn { Header = Lang.wAppointmentStatus, DisplayMemberBinding = new Binding("wAppointmentStatus") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.CreditControlAppointmentStatusLst.Options } };
            GridViewColumn _Col_wIOUType = new GridViewColumn { Header = Lang.global_txtTypeCode, DisplayMemberBinding = new Binding("wIOUType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.IOUTypeLst.Options } };

            //Comm
            GridViewColumn _Col_wComm = new GridViewColumn { Header = Lang.txtCommission, DisplayMemberBinding = new Binding("wComm") { StringFormat = ConstantString.STR_AMT_FORMAT } };

            //PopCS_CI_M_Amount
            GridViewColumn _Col_wMthInterest = new GridViewColumn { Header = Lang.wMthInterestAmt, DisplayMemberBinding = new Binding("wMthInterestAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wMthInterestAmtHKD = new GridViewColumn { Header = Lang.txtToHKD, DisplayMemberBinding = new Binding("wMthInterestAmtHKD") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wMthInterestAmtRatedTo = new GridViewColumn { Header = Lang.wMthInterestAmt, DisplayMemberBinding = new Binding("wMthInterestAmtRatedTo") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            GridViewColumn _Col_wHoldChipAmt = new GridViewColumn { Header = Lang.global_txtHoldChipAmt10K, DisplayMemberBinding = new Binding("wHoldChipAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wHoldChipAmtHKD = new GridViewColumn { Header = Lang.txtToHKD, DisplayMemberBinding = new Binding("wHoldChipAmtHKD") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            #endregion Define GridViewColumn

            #region Define Dev GridColumn
            ObservableCollection<GridColumn> _DevGridCol = new ObservableCollection<GridColumn>();

            // Template
            //裏面綁定的是wAgentCode_Display
            GridColumn _Dev_Col_wAgentCode = new GridColumn { Header = Lang.global_txtAgent, CellTemplate = Application.Current.FindResource("Dev_Template_AgentCode") as DataTemplate };
            //裏面綁定的是wAgentCode_Display,  但wAgentCodeIn參數為 wAgentCodeIn_Display
            GridColumn _Dev_Col_wAgentCodeIn_Display = new GridColumn { Header = Lang.global_txtAgent, CellTemplate = Application.Current.FindResource("Template_AgentCodeIn_Display") as DataTemplate };
            //裏面綁定的是wAgentCode
            GridColumn _Dev_Col_wAgentCode_wAgentCode = new GridColumn { Header = Lang.global_txtAgent, CellTemplate = Application.Current.FindResource("Template_AgentCode_wAgentCode") as DataTemplate };
            GridColumn _Dev_Col_wDnAgentCode_wAgentCode = new GridColumn { Header = Lang.txtUnderAgent + Lang.global_txtAgent, CellTemplate = Application.Current.FindResource("Template_DnAgentCode") as DataTemplate };
            GridColumn _Dev_Col_wRefNo = new GridColumn { Header = Lang.wRefNo, CellTemplate = Application.Current.FindResource("Dev_Template_IOURefNo") as DataTemplate };
            GridColumn _Dev_Col_wRemark = new GridColumn { Header = Lang.wRemark, CellTemplate = Application.Current.FindResource("Template_Remark") as DataTemplate };
            GridColumn _Dev_Col_wResponse = new GridColumn { Header = Lang.wResponse, CellTemplate = Application.Current.FindResource("Template_Remark") as DataTemplate };

            // Text
            GridColumn _Dev_Col_wCompName = new GridColumn { Header = Lang.wComp, Binding = new Binding("wCompName") };
            GridColumn _Dev_Col_wCompCName = new GridColumn { Header = Lang.wComp, Binding = new Binding("wCompCName") };
            GridColumn _Dev_Col_wCageCName = new GridColumn { Header = Lang.wComp, Binding = new Binding("wCageCName") };
            GridColumn _Dev_Col_wAgentCName = new GridColumn { Header = Lang.global_txtCName, Binding = new Binding("wAgentCName") };
            GridColumn _Dev_Col_wDnAgentCName = new GridColumn { Header = Lang.global_txtCName, Binding = new Binding("wDnAgentCName") };
            GridColumn _Dev_Col_wBorrower = new GridColumn { Header = Lang.global_txtBorrower, Binding = new Binding("wBorrower") };
            GridColumn _Dev_Col_wCreditDay = new GridColumn { Header = Lang.txtNumOfDay, Binding = new Binding("wCreditDay") };
            GridColumn _Dev_Col_wDaysPassed = new GridColumn { Header = Lang.wDaysPassed, Binding = new Binding("wDaysPassed") };
            GridColumn _Dev_Col_wUpdBy = new GridColumn { Header = Lang.wUpdBy, Binding = new Binding("wUpdBy") };
            GridColumn _Dev_Col_wUpdByCName = new GridColumn { Header = Lang.wUpdBy, Binding = new Binding("wUpdByCName") };
            GridColumn _Dev_Col_wRefNo_Text = new GridColumn { Header = Lang.wRefNo, Binding = new Binding("wRefNo") };
            GridColumn _Dev_Col_wDayIssueInterest = new GridColumn { Header = Lang.txtIssueInterestDate, Binding = new Binding("wDayIssueInterest") };
            GridColumn _Dev_Col_iouAgentCode = new GridColumn { Header = Lang.txtiouAgentCode, Binding = new Binding("wAgentCode_Display") };
            GridColumn _Dev_Col_iouAgentName = new GridColumn { Header = Lang.txtiouAgentName, Binding = new Binding("wAgentCName") };
            GridColumn _Dev_Col_wSite = new GridColumn { Header = Lang.txtArea, Binding = new Binding("wSite") };
            GridColumn _Dev_Col_wFreezeAgentCode = new GridColumn { Header = Lang.global_txtAgent, Binding = new Binding("wFreezeAgentCode") };
            GridColumn _Dev_Col_wFreezeAgentCName = new GridColumn { Header = Lang.global_txtCName, Binding = new Binding("wFreezeAgentCName") };
            GridColumn _Dev_Col_wDepositor = new GridColumn { Header = Lang.wDepositor, Binding = new Binding("wDepositor") };
            GridColumn _Dev_Col_wCustName = new GridColumn { Header = Lang.wCustName, Binding = new Binding("wCustName") };
            GridColumn _Dev_Col_wVoucherNo = new GridColumn { Header = Lang.wVoucherNo, Binding = new Binding("wVoucherNo") };
            GridColumn _Dev_Col_wRoomNo = new GridColumn { Header = Lang.wRoomNo, Binding = new Binding("wRoomNo") };
            GridColumn _Dev_Col_wExpTypeCode = new GridColumn { Header = Lang.wExpTypeCode, Binding = new Binding("wExpTypeCode") };
            GridColumn _Dev_Col_wExpDesc = new GridColumn { Header = Lang.wExpDesc, Binding = new Binding("wExpDesc") };
            GridColumn _Dev_Col_wUnit = new GridColumn { Header = Lang.wUnit, Binding = new Binding("wUnit") };
            GridColumn _Dev_Col_wRoomCfmCode = new GridColumn { Header = Lang.wRoomCfmCode, Binding = new Binding("wRoomCfmCode") };
            GridColumn _Dev_Col_wChipCode = new GridColumn { Header = Lang.global_txtChip, Binding = new Binding("wChipCode") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.ChipCodeOptLst.Options } };
            GridColumn _Dev_Col_wYearMth = new GridColumn { Header = Lang.txtYearMth, Binding = new Binding("wYearMth") };
            GridColumn _Dev_Col_wSettleAmt_CurMthEnd_Inst = new GridColumn { Header = Lang.txtCurrentSettleAmt_MthEnd_Inst, Binding = new Binding("wSettleAmt_CurMthEnd_Inst") { Converter = new ProperDecimalConverter(), ConverterParameter = "N2" } };
            GridColumn _Dev_Col_wExpirePeriod = new GridColumn { Header = Lang.wExpirePeriod, Binding = new Binding("wExpirePeriod") };
            GridColumn _Dev_Col_wRemark_Instant = new GridColumn { Header = Lang.txtMthEndInstantDtl, Binding = new Binding("wRemark_Instant") };
            GridColumn _Dev_Col_txtAmount = new GridColumn { Header = Lang.wAmount, Binding = new Binding("wAmount") { Converter = new ProperDecimalConverter(), ConverterParameter = "N2" } };
            GridColumn _Dev_Col_txtOutstandAmt = new GridColumn { Header = Lang.txtOutstandAmt, Binding = new Binding("wOutstandAmt") { Converter = new ProperDecimalConverter(), ConverterParameter = "N2" } };
            GridColumn _Dev_Col_wRollTypeCodeCName = new GridColumn { Header = Lang.txtRollTypeCode, Binding = new Binding("wRollTypeCodeCName") };


            //DateTime
            GridColumn _Dev_Col_wCheckOutDateTime = new GridColumn { Header = Lang.txtIOUTime, Binding = new Binding("wCheckOutDateTime") { StringFormat = ConstantString.STR_DATETIME } };
            GridColumn _Dev_Col_wUpdDt = new GridColumn { Header = Lang.wUpdDt, Binding = new Binding("wUpdDt") { StringFormat = ConstantString.STR_DATETIME } };
            GridColumn _Dev_Col_wInterestDate = new GridColumn { Header = Lang.wInterestDateTime, Binding = new Binding("wInterestDate") { StringFormat = ConstantString.STR_DATE } };
            GridColumn _Dev_Col_SettlementDate = new GridColumn { Header = Lang.txtSettlementDate, Binding = new Binding("wCheckOutDateTime") { StringFormat = ConstantString.STR_DATETIME } };
            GridColumn _Dev_Col_wDate = new GridColumn { Header = Lang.global_txtInputDate, Binding = new Binding("wDate") { StringFormat = ConstantString.STR_DATE } };
            GridColumn _Dev_Col_wCurDateTime = new GridColumn { Header = Lang.wCurDateTime, Binding = new Binding("wCurDateTime") { StringFormat = ConstantString.STR_DATETIME } };
            GridColumn _Dev_Col_wRoomBookDt = new GridColumn { Header = Lang.wRoomBookDt, Binding = new Binding("wRoomBookDt") { StringFormat = ConstantString.STR_DATE } };
            GridColumn _Dev_Col_wRoomCheckInDt = new GridColumn { Header = Lang.wRoomCheckInDt, Binding = new Binding("wRoomCheckInDt") { StringFormat = ConstantString.STR_DATE } };
            GridColumn _Dev_Col_wRoomDeptDt = new GridColumn { Header = Lang.wRoomDeptDt, Binding = new Binding("wRoomDeptDt ") { StringFormat = ConstantString.STR_DATETIME } };
            GridColumn _Dev_Col_wVoucherDt = new GridColumn { Header = Lang.wVoucherDt, Binding = new Binding("wVoucherDt ") { StringFormat = ConstantString.STR_DATE } };

            // Amount
            GridColumn _Dev_Col_wCapitalAmt = new GridColumn { Header = Lang.wCapitalAmt, Binding = new Binding("wCapitalAmt") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wCapitalAmtHKD = new GridColumn { Header = Lang.wCapitalAmtHKD, Binding = new Binding("wCapitalAmtRatedTo") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wForeignCapitalAmt = new GridColumn { Header = Lang.wForeignCapitalAmt, Binding = new Binding("wForeignCapitalAmt") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wCreditAmt = new GridColumn { Header = Lang.wCreditAmt, Binding = new Binding("wCreditAmt") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wCreditAmtHKD = new GridColumn { Header = Lang.wCreditAmtHKD, Binding = new Binding("wCreditAmtHKD") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wAmount = new GridColumn { Header = Lang.txtIOU10k, Binding = new Binding("wAmount") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wPendingAmount = new GridColumn { Header = Lang.wPendingAmount, Binding = new Binding("wOutstanding") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wOutstanding = new GridColumn { Header = Lang.wPendingAmount, Binding = new Binding("wOutstanding") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wOutstanding_TextAmt = new GridColumn { Header = Lang.global_txtAmount10k, Binding = new Binding("wOutstanding") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wRealDeduction = new GridColumn { Header = Lang.wDeduct_10K, Binding = new Binding("wRealDeduction") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wRealOutStanding = new GridColumn { Header = Lang.wRealOutStanding_10K, Binding = new Binding("wRealOutStanding") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wMthInterestAmt = new GridColumn { Header = Lang.wMthInterestAmt, Binding = new Binding("wAmount") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wFreezeAmt = new GridColumn { Header = Lang.wFreezeAmt, Binding = new Binding("wOutstanding") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wConfrimInterestAmount = new GridColumn { Header = Lang.txtInterest, Binding = new Binding("wConfrimInterestAmount") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wConfrimPoint = new GridColumn { Header = Lang.wConfirmPoint, Binding = new Binding("wConfrimPoint") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wRollingAmt = new GridColumn { Header = Lang.wRollingAmt, Binding = new Binding("wRollingAmt") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wCashChip = new GridColumn { Header = Lang.wCashChip_Tenk, Binding = new Binding("wCashChip") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wGrpTotAmt_Cash = new GridColumn { Header = Lang.wCashChip_ToNew_Tenk, Binding = new Binding("wGrpTotAmt_Cash") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wNNChip = new GridColumn { Header = Lang.wNNChip10k, Binding = new Binding("wNNChip") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wTotalAmount = new GridColumn { Header = Lang.wTotalAmount10k, Binding = new Binding("wTotalAmount") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wAmount_CashChip = new GridColumn { Header = Lang.wCashChip_Tenk, Binding = new Binding("wAmount") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wGrpTotAmt = new GridColumn { Header = Lang.wTotalAmount10k, Binding = new Binding("wGrpTotAmt") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wAmount_Total = new GridColumn { Header = Lang.wSumAmount, Binding = new Binding("wAmount") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridColumn _Dev_Col_wRoomExpAmt = new GridColumn { Header = Lang.wRoomExpAmt, Binding = new Binding("wRoomExpAmt") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridColumn _Dev_Col_wPrice = new GridColumn { Header = Lang.wPrice, Binding = new Binding("wPrice") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridColumn _Dev_Col_wCashRollS = new GridColumn { Header = Lang.wCashRollS_10k, Binding = new Binding("wCashRollS") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wCashRollC = new GridColumn { Header = Lang.wCashRollC_10k, Binding = new Binding("wCashRollC") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wIOURoll = new GridColumn { Header = Lang.wIOURoll_10k, Binding = new Binding("wIOURoll") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wCIOURoll = new GridColumn { Header = Lang.wCIOURoll_10k, Binding = new Binding("wCIOURoll") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wTotRollAmt = new GridColumn { Header = Lang.wTotRollAmt_10k, Binding = new Binding("wTotRollAmt") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wDailyBal = new GridColumn { Header = Lang.wDailyBal, Binding = new Binding("wDailyBal") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wMthBal = new GridColumn { Header = Lang.wMthBal, Binding = new Binding("wMthBal") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wCageDailyBal = new GridColumn { Header = Lang.wCageDailyBal, Binding = new Binding("wCageDailyBal") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wCageMthBal = new GridColumn { Header = Lang.wCageMthBal, Binding = new Binding("wCageMthBal") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wPendingAmount_wPendingAmount = new GridColumn { Header = Lang.wPendingAmount, Binding = new Binding("wPendingAmount") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wOutstandAmt = new GridColumn { Header = Lang.wPendingAmount, Binding = new Binding("wOutstandAmt") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wOutstandAmtHKD = new GridColumn { Header = Lang.wOutstandAmountHKD, Binding = new Binding("wOutstandAmtHKD") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };


            GridColumn _Dev_Col_wIOUFreezeAmt = new GridColumn { Header = Lang.wFreezeAmt, Binding = new Binding("wIOUFreezeAmt") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wMthInterestAmt_V2 = new GridColumn { Header = Lang.wMthInterestAmt, Binding = new Binding("wMthInterestAmt") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wOutstanding_V2 = new GridColumn { Header = Lang.wPendingAmount, Binding = new Binding("wOutstanding_Sum") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wRealOutStanding_V2 = new GridColumn { Header = Lang.wRealOutStanding_10K, Binding = new Binding("wRealOutstanding_Sum") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };

            GridColumn _Dev_Col_wOutstanding_V2_OD = new GridColumn { Header = Lang.wPendingAmount, Binding = new Binding("wOutstanding_OD_Sum") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wRealOutStanding_V2_OD = new GridColumn { Header = Lang.wRealOutStanding_10K, Binding = new Binding("wRealOutstanding_OD_Sum") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };

            GridColumn _Dev_Col_wOutstanding_V2_NS = new GridColumn { Header = Lang.wPendingAmount, Binding = new Binding("wOutstanding_NSettle") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wOutstanding_V2_Store = new GridColumn { Header = Lang.wPendingAmount, Binding = new Binding("wOutstanding_Store") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };

            //Type
            GridColumn _Dev_Col_wIOUType = new GridColumn { Header = Lang.global_txtTypeCode, Binding = new Binding("wIOUType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.IOUTypeLst.Options } };
            GridColumn _Dev_Col_wCurrCode = new GridColumn { Header = Lang.global_txtCurrCode, Binding = new Binding("wCurrCode") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.CurrCodeLst.Options } };
            GridColumn _Dev_Col_wCurCode = new GridColumn { Header = Lang.global_txtCurrCode, Binding = new Binding("wCurCode") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.CurrCodeLst.Options } };
            GridColumn _Dev_Col_wTranType_Chip = new GridColumn { Header = Lang.wType, Binding = new Binding("wTranType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.ChipTranTypeLst.Options } };
            GridColumn _Dev_Col_wTranType_IOU = new GridColumn { Header = Lang.global_txtTypeCode, Binding = new Binding("wTranType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.IOUTranTypeLst.Options_IOU } };
            GridColumn _Dev_Col_wMType = new GridColumn { Header = Lang.global_txtTypeCode, Binding = new Binding("wMType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.AgentSummaryMTypeLst.Options } };

            //集團
            GridColumn _Dev_Col_wBAmount = new GridColumn { Header = Lang.wBAmount_10k, Binding = new Binding("wBAmount") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wBChip_Win = new GridColumn { Header = Lang.global_txtChipWin, Binding = new Binding("wBChip_Win") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wBChip_Store = new GridColumn { Header = Lang.typeChip_StoreC, Binding = new Binding("wBChip_Store") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wBAmountHKD = new GridColumn { Header = Lang.txtToHKD, Binding = new Binding("wBAmountHKD") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wHoldChipAmt = new GridColumn { Header = Lang.global_txtHoldChipAmt10K, Binding = new Binding("wHoldChipAmt") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wHoldChipAmtHKD = new GridColumn { Header = Lang.txtToHKD, Binding = new Binding("wHoldChipAmtHKD") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };

            //還款方案
            GridColumn _Dev_Col_wIOUNonOutstandingExpire = new GridColumn { Header = Lang.wIOUNonOutstandingExpire, Binding = new Binding("wIOUNonOutstandingExpire") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wIOUOutstandingExpire = new GridColumn { Header = Lang.wIOUOutstandingExpire, Binding = new Binding("wIOUOutstandingExpire") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wOperationNonOutstandingExpire = new GridColumn { Header = Lang.wOperationNonOutstandingExpire, Binding = new Binding("wOperationNonOutstandingExpire") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wOperationOutstandingExpire = new GridColumn { Header = Lang.wOperationOutstandingExpire, Binding = new Binding("wOperationOutstandingExpire") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wForeignNonOutstandingExpire = new GridColumn { Header = Lang.wForeignNonOutstandingExpire, Binding = new Binding("wForeignNonOutstandingExpire") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wForeignOutstandingExpire = new GridColumn { Header = Lang.wForeignOutstandingExpire, Binding = new Binding("wForeignOutstandingExpire") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wLastContactDate = new GridColumn { Header = "", CellTemplate = Application.Current.FindResource("Template_PaymentSolution_Date") as DataTemplate };


            //PopCS_CA_Rolling
            GridColumn _Dev_Col_wRollAmt = new GridColumn { Header = Lang.wRollingAmt, Binding = new Binding("wRolling") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wRollAmtHKD = new GridColumn { Header = Lang.txtToHKD, Binding = new Binding("wRollingHKD") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };

            //PopCS_CA_ChipTranI
            GridColumn _Dev_Col_wIAmount = new GridColumn { Header = Lang.wCashChip_Tenk, Binding = new Binding("wIAmount") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wIAmountHKD = new GridColumn { Header = Lang.txtToHKD, Binding = new Binding("wIAmountHKD") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };

            //PopCS_CI_M_Amount
            GridColumn _Dev_Col_wMthInterest = new GridColumn { Header = Lang.wMthInterestAmt, Binding = new Binding("wMthInterestAmt") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };
            GridColumn _Dev_Col_wMthInterestAmtHKD = new GridColumn { Header = Lang.txtToHKD, Binding = new Binding("wMthInterestAmtHKD") { Converter = __converter_10K }, EditSettings = Application.Current.FindResource("Mask_Num4") as DevExpress.Xpf.Editors.Settings.BaseEditSettings };


            //PopupGetAgentComm, PopupGetAgentSharePoint, PopupGetAgentNonSharePoint
            GridColumn _Dev_Col_wCommRate = new GridColumn { Header = Lang.wCommRate, Binding = new Binding("wCommRate") };
            GridColumn _Dev_Col_wDrinkRate = new GridColumn { Header = Lang.wDrinkRate, Binding = new Binding("wDrinkRate") };
            GridColumn _Dev_Col_wRollingOrg = new GridColumn { Header = Lang.wRolling, Binding = new Binding("wRollingOrg") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridColumn _Dev_Col_wCommOrg = new GridColumn { Header = Lang.wComm, Binding = new Binding("wCommOrg") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridColumn _Dev_Col_wDrinkShareOrg = new GridColumn { Header = Lang.wDrinkShare, Binding = new Binding("wDrinkShareOrg") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridColumn _Dev_Col_wDrinkNonShareOrg = new GridColumn { Header = Lang.wDrinkNonShare, Binding = new Binding("wDrinkNonShareOrg") { StringFormat = ConstantString.STR_AMT_FORMAT } };
            GridColumn _Dev_Col_wDrinkGrpStr = new GridColumn { Header = Lang.wDrinkGrp, Binding = new Binding("wDrinkGrpStr") };
            GridColumn _Dev_Col_wIsLocalCapitalStr = new GridColumn { Header = Lang.wIsLocalCapital, Binding = new Binding("wIsLocalCapitalStr") };
            #endregion

            #region Create Grid Column
            switch (_pPage) {
                case "PopCS_CI_SO_Amount":
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wCapitalAmt);
                    _GridView.Columns.Add(_Col_wForeignCapitalAmt);
                    _GridView.Columns.Add(_Col_wToCurrCode);
                    _GridView.Columns.Add(_Col_wCapitalAmtRatedTo);
                    break;

                case "PopCS_CI_M_Amount":
                    //_GridView.Columns.Add(_Col_wCompCName);
                    _GridView.Columns.Add(_Col_wCageCName);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wMthInterest);
                    //_GridView.Columns.Add(_Col_wMthInterestAmtHKD);
                    _GridView.Columns.Add(_Col_wMthInterestAmtRatedTo);
                    break;

                case "PopCS_CI_CREDITAMT_Amount":
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wCreditAmt);
                    _GridView.Columns.Add(_Col_wToCurrCode);
                    _GridView.Columns.Add(_Col_wCreditAmtRatedTo);
                    //_GridView.Columns.Add(_Col_wCreditAmtHKD);
                    break;

                //已簽額
                case "Dev_PopCS_wRealOutstanding_Sum":
                    _DevGridCol.Add(_Dev_Col_wAgentCode);
                    _DevGridCol.Add(_Dev_Col_wAgentCName);
                    _DevGridCol.Add(_Dev_Col_wCapitalAmt);
                    _DevGridCol.Add(_Dev_Col_wMthInterestAmt_V2);
                    _DevGridCol.Add(_Dev_Col_wIOUFreezeAmt);

                    _DevGridCol.Add(_Dev_Col_wOutstanding_V2);
                    _DevGridCol.Add(_Dev_Col_wRealOutStanding_V2);
                    break;

                //過期
                case "Dev_PopCS_wRealOutstanding_OD_Sum":
                    _DevGridCol.Add(_Dev_Col_wAgentCode);
                    _DevGridCol.Add(_Dev_Col_wAgentCName);
                    _DevGridCol.Add(_Dev_Col_wCapitalAmt);
                    _DevGridCol.Add(_Dev_Col_wMthInterestAmt_V2);
                    _DevGridCol.Add(_Dev_Col_wIOUFreezeAmt);

                    _DevGridCol.Add(_Dev_Col_wOutstanding_V2_OD);
                    _DevGridCol.Add(_Dev_Col_wRealOutStanding_V2_OD);
                    break;

                //未結算
                case "Dev_PopCS_wOutstanding_NSettle":
                    _DevGridCol.Add(_Dev_Col_wAgentCode);
                    _DevGridCol.Add(_Dev_Col_wAgentCName);
                    _DevGridCol.Add(_Dev_Col_wCapitalAmt);
                    _DevGridCol.Add(_Dev_Col_wMthInterestAmt_V2);
                    _DevGridCol.Add(_Dev_Col_wIOUFreezeAmt);

                    _DevGridCol.Add(_Dev_Col_wOutstanding_V2_NS);
                    break;

                //暫存未取
                case "Dev_PopCS_wOutstanding_Store":
                    _DevGridCol.Add(_Dev_Col_wAgentCode);
                    _DevGridCol.Add(_Dev_Col_wAgentCName);
                    _DevGridCol.Add(_Dev_Col_wCapitalAmt);
                    _DevGridCol.Add(_Dev_Col_wMthInterestAmt_V2);
                    _DevGridCol.Add(_Dev_Col_wIOUFreezeAmt);

                    _DevGridCol.Add(_Dev_Col_wOutstanding_V2_Store);
                    break;

                case "Dev_PopCS_CI_FREEZE_Amount":
                case "Dev_PopCS_CI_FREEZE_Amount_p":
                    _GridView.Columns.Add(_Col_iouAgentCode);
                    _GridView.Columns.Add(_Col_iouAgentName);
                    _GridView.Columns.Add(_Col_wFreezeAgentCode);
                    _GridView.Columns.Add(_Col_wFreezeAgentCName);
                    _GridView.Columns.Add(_Col_wFreezeAmt);
                    _GridView.Columns.Add(_Col_wRefNo);
                    break;

                case "Dev_PopCS_CI_EXPCREDITAMT_Amount_p":
                    _GridView.Columns.Add(_Col_wInterestDate);
                    _GridView.Columns.Add(_Col_wConfrimInterestAmount);
                    _GridView.Columns.Add(_Col_wConfrimPoint);
                    break;

                case "Dev_PopCS_CI_SO_IOUNotExpired":
                case "Dev_PopCS_CI_SO_IOUNotExpired_p":
                case "Dev_PopCS_CI_CREDITAMTU_IOUNotExpired":
                case "Dev_PopCS_CI_CREDITAMTU_IOUNotExpired_p":
                case "Dev_PopCS_CI_CASHTYPECH_IOUNotExpired":
                case "Dev_PopCS_CI_SO_IOUExpired":
                case "Dev_PopCS_CI_SO_IOUExpired_p":
                case "Dev_PopCS_CI_CREDITAMTU_IOUExpired":
                case "Dev_PopCS_CI_CREDITAMTU_IOUExpired_p":
                case "Dev_PopCS_CI_CASHTYPECH_IOUExpired":
                case "Dev_PopCS_CI_SO_IOU":
                case "Dev_PopCS_CI_SO_IOU_p":
                case "Dev_PopCS_CI_CREDITAMTU_IOU":
                case "Dev_PopCS_CI_CREDITAMTU_IOU_p":
                case "Dev_PopCS_CI_CASHTYPECH_IOU":
                    _DevGridCol.Add(_Dev_Col_wCageCName);
                    _DevGridCol.Add(_Dev_Col_wAgentCode);
                    _DevGridCol.Add(_Dev_Col_wAgentCName);
                    _DevGridCol.Add(_Dev_Col_wCheckOutDateTime);
                    _DevGridCol.Add(_Dev_Col_wBorrower);
                    _DevGridCol.Add(_Dev_Col_wRefNo);
                    _DevGridCol.Add(_Dev_Col_wAmount);
                    _DevGridCol.Add(_Dev_Col_wOutstanding);
                    _DevGridCol.Add(_Dev_Col_wRemark);
                    _DevGridCol.Add(_Dev_Col_wCreditDay);
                    _DevGridCol.Add(_Dev_Col_wDaysPassed);
                    _DevGridCol.Add(_Dev_Col_wUpdBy);

                    //--------------------------------------------

                    _GridView.Columns.Add(_Col_wCageCName);
                    _GridView.Columns.Add(_Col_wAgentCode);
                    _GridView.Columns.Add(_Col_wAgentCName);
                    _GridView.Columns.Add(_Col_wCheckOutDateTime);
                    _GridView.Columns.Add(_Col_wBorrower);
                    _GridView.Columns.Add(_Col_wRefNo);
                    _GridView.Columns.Add(_Col_wAmount);
                    _GridView.Columns.Add(_Col_wPendingAmount);
                    _GridView.Columns.Add(_Col_wRemark);
                    _GridView.Columns.Add(_Col_wCreditDay);
                    _GridView.Columns.Add(_Col_wDaysPassed);
                    _GridView.Columns.Add(_Col_wUpdBy);
                    break;

                case "Dev_PopCS_CI_FOREIGN_IOUNotExpired":
                case "Dev_PopCS_CI_FOREIGN_IOUNotExpired_p":
                case "Dev_PopCS_CI_OPERATE_IOUNotExpired":
                case "Dev_PopCS_CI_OPERATE_IOUNotExpired_p":
                case "Dev_PopCS_CI_FOREIGN_IOUExpired":
                case "Dev_PopCS_CI_FOREIGN_IOUExpired_p":
                case "Dev_PopCS_CI_FOREIGN_IOUExpired_Loan":
                case "Dev_PopCS_CI_FOREIGN_IOUExpired_Loan_p":
                case "Dev_PopCS_CI_OPERATE_IOUExpired":
                case "Dev_PopCS_CI_OPERATE_IOUExpired_p":
                case "Dev_PopCS_CI_OPERATE_IOUExpired_Loan":
                case "Dev_PopCS_CI_OPERATE_IOUExpired_Loan_p":
                case "Dev_PopCS_CI_FOREIGN_IOU":
                case "Dev_PopCS_CI_FOREIGN_IOU_p":
                case "Dev_PopCS_CI_FOREIGN_IOU_Loan":
                case "Dev_PopCS_CI_FOREIGN_IOU_Loan_p":
                case "Dev_PopCS_CI_FOREIGN_IOU_Store":
                case "Dev_PopCS_CI_FOREIGN_IOU_Store_p":
                case "Dev_PopCS_CI_FOREIGN_IOU_NSettle":
                case "Dev_PopCS_CI_FOREIGN_IOU_NSettle_p":
                case "Dev_PopCS_CI_OPERATE_IOU":
                case "Dev_PopCS_CI_OPERATE_IOU_p":
                case "Dev_PopCS_CI_OPERATE_IOU_Loan":
                case "Dev_PopCS_CI_OPERATE_IOU_Loan_p":
                case "Dev_PopCS_CI_OPERATE_IOU_Store":
                case "Dev_PopCS_CI_OPERATE_IOU_Store_p":
                case "Dev_PopCS_CI_OPERATE_IOU_NSettle":
                case "Dev_PopCS_CI_OPERATE_IOU_NSettle_p":
                    _DevGridCol.Add(_Dev_Col_wCageCName);
                    _DevGridCol.Add(_Dev_Col_wSite);
                    _DevGridCol.Add(_Dev_Col_wAgentCode);
                    _DevGridCol.Add(_Dev_Col_wAgentCName);
                    _DevGridCol.Add(_Dev_Col_SettlementDate);
                    _DevGridCol.Add(_Dev_Col_wBorrower);
                    _DevGridCol.Add(_Dev_Col_wRefNo);
                    _DevGridCol.Add(_Dev_Col_wAmount);
                    _DevGridCol.Add(_Dev_Col_wOutstanding);
                    _DevGridCol.Add(_Dev_Col_wRemark);
                    _DevGridCol.Add(_Dev_Col_wCreditDay);
                    _DevGridCol.Add(_Dev_Col_wDaysPassed);
                    _DevGridCol.Add(_Dev_Col_wIOUType);
                    _DevGridCol.Add(_Dev_Col_wUpdBy);

                    //------------------------------------------------

                    _GridView.Columns.Add(_Col_wCageCName);
                    _GridView.Columns.Add(_Col_wSite);
                    _GridView.Columns.Add(_Col_wAgentCode);
                    _GridView.Columns.Add(_Col_wAgentCName);
                    _GridView.Columns.Add(_Col_SettlementDate);
                    _GridView.Columns.Add(_Col_wBorrower);
                    _GridView.Columns.Add(_Col_wRefNo);
                    _GridView.Columns.Add(_Col_wAmount);
                    _GridView.Columns.Add(_Col_wPendingAmount);
                    _GridView.Columns.Add(_Col_wRemark);
                    _GridView.Columns.Add(_Col_wCreditDay);
                    _GridView.Columns.Add(_Col_wDaysPassed);
                    _GridView.Columns.Add(_Col_wIOUType);
                    _GridView.Columns.Add(_Col_wUpdBy);
                    break;

                case "PopCS_CA_HoldChipAmt":
                    //_GridView.Columns.Add(_Col_wCompCName);
                    _GridView.Columns.Add(_Col_wCageCName);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wHoldChipAmt);
                    break;
            }
            #endregion

            switch (_pPage) {
                #region Dev Call Popup
                //已簽額
                case "Dev_PopCS_wRealOutstanding_Sum":
                    CreatePopup_DevTreeList(new PopupDevGridModel() {
                        pCol = _DevGridCol,
                        pDataSet = new List<object>(GetAgentSummaryCredit_Dtl_V2(new Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V2Rt() {
                            pAgentCodeIn = _pValue,
                            pCreditType = 'A'
                        }).wLst.Where(q => q.wOutstanding_Sum > 0)),
                        pTitle = Lang.txtDetailInfo,
                        pKeyFieldName = "wAgentCodeIn",
                        pParentFieldName = "wUpLvlAgentCodeIn"

                    });
                    break;

                //過期
                case "Dev_PopCS_wRealOutstanding_OD_Sum":
                    CreatePopup_DevTreeList(new PopupDevGridModel() {
                        pCol = _DevGridCol,
                        pDataSet = new List<object>(GetAgentSummaryCredit_Dtl_V2(new Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V2Rt() {
                            pAgentCodeIn = _pValue,
                            pCreditType = 'A'
                        }).wLst.Where(q => q.wOutstanding_OD_Sum > 0)),
                        pTitle = Lang.txtDetailInfo,
                        pKeyFieldName = "wAgentCodeIn",
                        pParentFieldName = "wUpLvlAgentCodeIn"

                    });
                    break;

                //未結算
                case "Dev_PopCS_wOutstanding_NSettle":
                    CreatePopup_DevTreeList(new PopupDevGridModel() {
                        pCol = _DevGridCol,
                        pDataSet = new List<object>(GetAgentSummaryCredit_Dtl_V2(new Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V2Rt() {
                            pAgentCodeIn = _pValue,
                            pCreditType = 'A'
                        }).wLst.Where(q => q.wOutstanding_NSettle > 0)),
                        pTitle = Lang.txtDetailInfo,
                        pKeyFieldName = "wAgentCodeIn",
                        pParentFieldName = "wUpLvlAgentCodeIn"

                    });
                    break;

                //暫存未取
                case "Dev_PopCS_wOutstanding_Store":
                    CreatePopup_DevTreeList(new PopupDevGridModel() {
                        pCol = _DevGridCol,
                        pDataSet = new List<object>(GetAgentSummaryCredit_Dtl_V2(new Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V2Rt() {
                            pAgentCodeIn = _pValue,
                            pCreditType = 'A'
                        }).wLst.Where(q => q.wOutstanding_Store > 0)),
                        pTitle = Lang.txtDetailInfo,
                        pKeyFieldName = "wAgentCodeIn",
                        pParentFieldName = "wUpLvlAgentCodeIn"

                    });
                    break;

                case "Dev_PopCS_CI_FREEZE_Amount":
                    #region PopCS_CI_FREEZE_Amount
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(GetAgentSummaryCredit_FreezeDtl(new Base.BaseService.GetAgentSummaryCredit_FreezeDtlRt() { pAgentCodeIn = _pValue, pIsUpAgent = 'Y' }).wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    #endregion PopCS_CI_FREEZE_Amount
                    break;

                case "Dev_PopCS_CI_FREEZE_Amount_p":
                    #region PopCS_CI_FREEZE_Amount_p
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(GetAgentSummaryCredit_FreezeDtl(new Base.BaseService.GetAgentSummaryCredit_FreezeDtlRt() { pAgentCodeIn = _pValue, pIsUpAgent = 'N' }).wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    #endregion PopCS_CI_FREEZE_Amount_p
                    break;

                case "Dev_PopCS_CI_EXPCREDITAMT_Amount_p":

                    #region PopCS_CI_EXPCREDITAMT_Amount_p

                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(_repository.GetMonthlyInterest(new GetMonthlyInterestRt() { pAgentCodeIn = _pValue, pStatus = "A" }).wLst.OrderBy(o => o.wAgentCode_Display).ThenByDescending(o => o.wCurDateTime)),
                        pTitle = Lang.txtDetailInfo
                    });
                    #endregion PopCS_CI_EXPCREDITAMT_Amount_p
                    break;

                case "Dev_PopCS_CI_SO_IOUNotExpired":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'Y', "SO", "N").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_SO_IOUNotExpired_p":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "SO", "N").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_CREDITAMTU_IOUNotExpired":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'Y', "IOU", "N").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_CREDITAMTU_IOUNotExpired_p":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "IOU", "N").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_CASHTYPECH_IOUNotExpired":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "CH", "N").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_SO_IOUExpired":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'Y', "SO", "OD").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_SO_IOUExpired_p":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "SO", "OD").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_CREDITAMTU_IOUExpired":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'Y', "IOU", "OD").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_CREDITAMTU_IOUExpired_p":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "IOU", "OD").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_CASHTYPECH_IOUExpired":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "CH", "OD").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_SO_IOU":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'Y', "SO", "ALL").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_SO_IOU_p":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "SO", "ALL").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_CREDITAMTU_IOU":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'Y', "IOU", "ALL").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_CREDITAMTU_IOU_p":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "IOU", "ALL").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_CASHTYPECH_IOU":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "CH", "ALL").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_FOREIGN_IOUNotExpired":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'Y', "F", "N").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_FOREIGN_IOUNotExpired_p":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "F", "N").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_OPERATE_IOUNotExpired":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'Y', "Y", "N").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_OPERATE_IOUNotExpired_p":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "Y", "N").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_FOREIGN_IOUExpired":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'Y', "F", "OD").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_FOREIGN_IOUExpired_p":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "F", "OD").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;
                case "Dev_PopCS_CI_FOREIGN_IOUExpired_Loan":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'Y', "F", "OD_L").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_FOREIGN_IOUExpired_Loan_p":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "F", "OD_L").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;
                case "Dev_PopCS_CI_OPERATE_IOUExpired":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'Y', "Y", "OD").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_OPERATE_IOUExpired_p":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "Y", "OD").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;
                case "Dev_PopCS_CI_OPERATE_IOUExpired_Loan":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'Y', "Y", "OD_L").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_OPERATE_IOUExpired_Loan_p":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "Y", "OD_L").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;
                case "Dev_PopCS_CI_FOREIGN_IOU":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'Y', "F", "ALL").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_FOREIGN_IOU_p":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "F", "ALL").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;
                case "Dev_PopCS_CI_FOREIGN_IOU_Loan":      // Loan
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'Y', "F", "L").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;
                case "Dev_PopCS_CI_FOREIGN_IOU_Loan_p":      // Loan
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "F", "L").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;
                case "Dev_PopCS_CI_FOREIGN_IOU_Store":      // Loan
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'Y', "F", "STORE").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;
                case "Dev_PopCS_CI_FOREIGN_IOU_Store_p":      // Loan
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "F", "STORE").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;
                case "Dev_PopCS_CI_FOREIGN_IOU_NSettle":      // Loan
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'Y', "F", "NS").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;
                case "Dev_PopCS_CI_FOREIGN_IOU_NSettle_p":      // Loan
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "F", "NS").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;
                case "Dev_PopCS_CI_OPERATE_IOU":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'Y', "Y", "ALL").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;

                case "Dev_PopCS_CI_OPERATE_IOU_p":
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "Y", "ALL").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;
                case "Dev_PopCS_CI_OPERATE_IOU_Loan":      // Loan
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'Y', "Y", "L").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;
                case "Dev_PopCS_CI_OPERATE_IOU_Loan_p":      // Loan
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "Y", "L").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;
                case "Dev_PopCS_CI_OPERATE_IOU_Store":      // Loan
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'Y', "Y", "STORE").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;
                case "Dev_PopCS_CI_OPERATE_IOU_Store_p":      // Loan
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "Y", "STORE").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;
                case "Dev_PopCS_CI_OPERATE_IOU_NSettle":      // Loan
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'Y', "Y", "NS").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;
                case "Dev_PopCS_CI_OPERATE_IOU_NSettle_p":      // Loan
                    CreatePopup_List(new PopupListModel() {
                        pView = _GridView,
                        pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(_pValue, 'N', "Y", "NS").wLst),
                        pTitle = Lang.txtDetailInfo
                    });
                    break;
                #endregion

                #region Other
                case "PopupCreditAppointment":
                    Check_ActionCodeProcess("INSERT", new ModelBase() { bRowID = -1, bAgentCodeIn = CreditControlAgent == null ? "" : CreditControlAgent.wAgentCodeIn }, "CREDITCONTROLLST_APPOINTMENT");
                    break;

                case "CCAssess":
                    Check_ActionCodeProcess("INSERT", new ModelBase() { bRowID = -1, bAgentCodeIn = CreditControlAgent == null ? "" : CreditControlAgent.wAgentCodeIn }, "CREDITCONTROLLST_ASSESS");
                    break;

                case "PenaltyProblem":
                    Check_ActionCodeProcess("INSERT", new ModelBase() { bRowID = -1, bAgentCodeIn = CreditControlAgent == null ? "" : CreditControlAgent.wAgentCodeIn }, "CREDITCONTROLLSTV2_PENALTYPROBLEM");
                    break;

                case "Notice":
                    Check_ActionCodeProcess("INSERT", new ModelBase() { bRowID = -1, bAgentCodeIn = CreditControlAgent == null ? "" : CreditControlAgent.wAgentCodeIn }, "CREDITCONTROLLSTV2_NOTICE");
                    break;

                case "PopCS_Amount":
                    if (CreditControlAgent != null) {
                        CreatePopup(typeof(CCAgentChipAmountByCurrCodeView), "", new AgentCreditControlModel() { bAgentCodeIn = CreditControlAgent.wAgentCodeIn }, true);
                    }
                    break;

                case "PopChipI_Amount":
                    //_GridView.Columns.Add(_Col_wCompCName);
                    _GridView.Columns.Add(_Col_wCageCName);
                    _GridView.Columns.Add(_Col_wCurDateTime);
                    _GridView.Columns.Add(_Col_wRefNo_Text);
                    _GridView.Columns.Add(_Col_wDepositor);
                    _GridView.Columns.Add(_Col_wTranType_Chip);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wCashChip);
                    _GridView.Columns.Add(_Col_wRemark);
                    _GridView.Columns.Add(_Col_wDate);
                    _GridView.Columns.Add(_Col_wUpdByCName);

                    GetChipTranRp _PopChipTranRp =
                        _repository.GetChipTran(new GetChipTranRt() {
                            pAgentCodeIn = CreditControlAgent.wAgentCodeIn,
                            pCompNo = 0,
                            pCageCodeIn = "",
                            pCurrCode = "",
                            pType = 'I',
                            pLocation = "",
                            bPageNum = 1,
                            bPageSize = int.MaxValue,
                            bCageCodeIn = "",
                            pIsSysTran = "Y"
                        });
                    if (_PopChipTranRp.msg == "OK") {
                        if (_PopChipTranRp.wRecordCount > 0) {
                            CreatePopup_List(new PopupListModel() {
                                pView = _GridView,
                                pDataSet = new List<object>(_PopChipTranRp.wLst),
                                pTitle = Lang.txtDetailInfo
                            });
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopChipTranRp.msg);
                    }
                    break;

                case "PopComm":
                    _GridView.Columns.Add(_Col_wYearMth);
                    _GridView.Columns.Add(_Col_wCompCName);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wComm);

                    GetCreditControl_CommDtlRp _PopCreditControlCommRp =
                        _repository.GetCreditControl_CommDtl(new GetCreditControl_CommDtlRt() {
                            pAgentCodeIn = CreditControlAgent.wAgentCodeIn
                        });
                    if (_PopCreditControlCommRp.msg == "OK") {
                        if (_PopCreditControlCommRp.wRecordCount > 0) {
                            CreatePopup_List(new PopupListModel() {
                                pView = _GridView,
                                pDataSet = new List<object>(_PopCreditControlCommRp.wLst),
                                pTitle = Lang.txtDetailInfo
                            });
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopCreditControlCommRp.msg);
                    }
                    break;


                case "ContactHistory":
                    #region "ContactHistory"
                    _GridView.Columns.Add(_Col_wContactDate);
                    _GridView.Columns.Add(_Col_wContactMethod);
                    _GridView.Columns.Add(_Col_wIOUOutstadningTTL);
                    _GridView.Columns.Add(_Col_wIOUOutstandingF);
                    _GridView.Columns.Add(_Col_wIOUOutstandingY);
                    _GridView.Columns.Add(_Col_wPenalty);
                    _GridView.Columns.Add(_Col_wResponse);
                    _GridView.Columns.Add(_Col_wSolution);
                    _GridView.Columns.Add(_Col_wSolutionExpDate);
                    _GridView.Columns.Add(_Col_wAppointmentStatus);
                    _GridView.Columns.Add(_Col_wRemark);
                    _GridView.Columns.Add(_Col_wLabel_Display);
                    _GridView.Columns.Add(_Col_wUpdByCName);

                    GetCreditControlAgentContactHistoryV2Rp __PopupAgentContentHistoryRp =
                      _repository.GetCreditControlAgentContactHistoryV2(new GetCreditControlAgentContactHistoryV2Rt() {
                          pAgentCodeIn = CreditControlAgent.wAgentCodeIn,
                          pIncludeSubsidiary = 'N'
                         , pIsAll = 'Y'

                      });
                    if (__PopupAgentContentHistoryRp.wRecordCount > 0) {
                        CreatePopup_List(new PopupListModel() {
                            pView = _GridView,
                            pDataSet = new List<object>(__PopupAgentContentHistoryRp.wLst),
                            pTitle = Lang.txtDetailInfo
                        });
                    }
                    #endregion "ContactHistory"
                    break;

                case "AgentSummary":
                    CreatePopup_AgentSummary(((GetCreditControlAgentListV2Result)_pRecord).wAgentCodeIn);
                    break;
                #endregion

                case "PopCS_CI_SO_Amount":
                    #region PopCS_CI_SO_Amount
                    GetAgentCapitalRp _PopCS_CI_SO_AmountData = _repository.GetAgentCapital(new GetAgentCapitalRt() { pAgentCodeIn = _pValue, pCurrCode = "HKD" });
                    if (_PopCS_CI_SO_AmountData.wRecordCount > 0) {
                        CreatePopup_List(new PopupListModel() {
                            pView = _GridView,
                            pDataSet = new List<object>(_PopCS_CI_SO_AmountData.wLst.OrderBy(o => o.wCurrCode)),
                            pTitle = Lang.txtDetailInfo
                        });
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                    #endregion PopCS_CI_SO_Amount
                    break;

                case "PopCS_CI_M_Amount":
                    #region PopCS_CI_M_Amount
                    GetAgentSummary_MthInterestByCompRp _PopMthInterestByCompRp = _repository.GetAgentSummary_MthInterestByComp(new GetAgentSummary_MthInterestByCompRt() {
                        pAgentCodeIn = _pValue,
                        pCurrCode = "HKD"
                    });

                    if (_PopMthInterestByCompRp.msg == "OK") {
                        if (_PopMthInterestByCompRp.wRecordCount > 0) {
                            CreatePopup(typeof(View.Popup.PopupCreditControlListView), "",
                            new PopupCreditControlListModel() {
                                pView = _GridView,
                                pDataSet = new List<object>(_PopMthInterestByCompRp.wLst),
                                pTitle = Lang.txtDetailInfo,
                                pAgentCodeIn = _pValue,
                                pCompNo = 0,
                                pCageCodeIn = "",
                                pCardCodeIn = "",
                                pCurrCode = "",
                                pLocation = "",
                                pPage = _pPage
                            },
                            true, ActionType.INSERT);

                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopMthInterestByCompRp.msg);
                    }
                    #endregion PopCS_CI_M_Amount
                    break;

                case "PopCS_CI_CREDITAMT_Amount":
                    #region PopCS_CI_CREDITAMT_Amount
                    GetAgentCredit_AgentSummaryRp _PopCS_CI_CREDITAMT_AmountData = _repository.GetAgentCredit_AgentSummary(new GetAgentCapitalRt() { pAgentCodeIn = _pValue, pCurrCode = "HKD" });
                    if (_PopCS_CI_CREDITAMT_AmountData.wRecordCount > 0) {
                        CreatePopup_List(new PopupListModel() {
                            pView = _GridView,
                            pDataSet = new List<object>(_PopCS_CI_CREDITAMT_AmountData.wLst.OrderBy(o => o.wCurrCode)),
                            pTitle = Lang.txtDetailInfo
                        });
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                    #endregion PopCS_CI_CREDITAMT_Amount
                    break;

                case "PopCS_CA_HoldChipAmt":

                    #region "PopCS_CA_HoldChipAmt"

                    GetAgentSummary_HoldChipAmtByCurrCodeRp _PopHoldChipAmtByCurrCodeRp =
                        _repository.GetAgentSummary_HoldChipAmtByCurrCode(new GetAgentSummary_HoldChipAmtByCurrCodeRt() {
                            pAgentCodeIn = CreditControlAgent.wAgentCodeIn,
                            pYear = UcTopDateVM.wYear,
                            pMonth = UcTopDateVM.wMonth,
                            pCompNo = UcCompAllStatusVM.wCompNo,
                            pCageCodeIn = UcCompAllStatusVM.wCageCodeIn,
                            pCurrCode = string.Empty,
                            pLocation = string.Empty
                        });
                    _GridView.Columns.Add(_Col_wHoldChipAmtHKD);
                    if (_PopHoldChipAmtByCurrCodeRp.msg == "OK") {
                        if (_PopHoldChipAmtByCurrCodeRp.wRecordCount > 0) {
                            CreatePopup(typeof(View.Popup.PopupAgentSummaryListView), "",
                            new PopupAgentSummaryListModel() {
                                pView = _GridView,
                                pDataSet = new List<object>(_PopHoldChipAmtByCurrCodeRp.wLst),
                                pTitle = Lang.txtDetailInfo,
                                pAgentCodeIn = CreditControlAgent.wAgentCodeIn,
                                pYear = UcTopDateVM.wYear,
                                pMonth = UcTopDateVM.wMonth,
                                pCompNo = UcCompAllStatusVM.wCompNo,
                                pCageCodeIn = UcCompAllStatusVM.wCageCodeIn,
                                pCurrCode = string.Empty,
                                pLocation = string.Empty,
                                pPage = _pPage
                            },
                            true, ActionType.INSERT);
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopHoldChipAmtByCurrCodeRp.msg);
                    }

                    #endregion "PopCS_CA_HoldChipAmt"

                    break;
                case "AssetsRecord":
                    if (CreditControlAgent != null) {
                        CreatePopup(typeof(CCAgentAssetsRecordView), "CCLst_AssetsRecord", new AgentCreditControlModel() { bAgentCodeIn = CreditControlAgent.wAgentCodeIn, pIncludeSubsidiary = IsTotal ? 'Y' : 'N' }, true);
                    }
                    break;
            }
        }

        private GetAgentSummaryCredit_UpLvl_Dtl_V2Rp Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(string pAgentCodeIn, char pIsUpAgent, string pType, string pMode) {
            return GetAgentSummaryCredit_UpLvl_Dtl_V2(new GetAgentSummaryCredit_UpLvl_Dtl_V2Rt() {
                pAgentCodeIn = pAgentCodeIn,
                pIsUpAgent = pIsUpAgent,
                pType = pType,
                pMode = pMode
            });
        }
        #endregion

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                // Call 信貸監控-約見內容
                case "CREDITCONTROLLST_APPOINTMENT":
                    if (pActionType == "INSERT") {
                        CreatePopup(typeof(CreditControlAppointmentView).Module.Name,
                            typeof(CreditControlAppointmentView).FullName,
                            "CreditControlLstV2",
                            pParam,
                            true,
                            ActionType.INSERT);
                    }
                    break;

                // Call 信貸監控-評估及意見
                case "CREDITCONTROLLST_ASSESS":
                    if (pActionType == "INSERT") {
                        CreatePopup(typeof(CreditControlAssessView).Module.Name,
                            typeof(CreditControlAssessView).FullName,
                            "CREDIT_CONTROL_ASSESS_VIEW",
                            pParam,
                            true,
                            ActionType.INSERT);
                    }
                    break;

                // Call 信貸監控-利息問題
                case "CREDITCONTROLLSTV2_PENALTYPROBLEM":
                    if (pActionType == "INSERT") {
                        CreatePopup(typeof(CreditControlPenaltyProblemView).Module.Name,
                            typeof(CreditControlPenaltyProblemView).FullName,
                            "",
                            pParam,
                            true,
                            ActionType.INSERT);
                    }
                    break;

                // Call 信貸監控-通報機制
                case "CREDITCONTROLLSTV2_NOTICE":
                    if (pActionType == "INSERT") {
                        CreatePopup(typeof(CreditControlNoticeView).Module.Name,
                            typeof(CreditControlNoticeView).FullName,
                            "",
                            pParam,
                            true,
                            ActionType.INSERT);
                    }
                    break;

                // Call 信貸監控-臨時額
                case "CREDITCONTROLLSTV2_TMPCREDIT":
                    if (pActionType == "INSERT") {
                        CreatePopup(typeof(CreditControlTmpCreditView).Module.Name,
                            typeof(CreditControlTmpCreditView).FullName,
                            "",
                            pParam,
                            true,
                            ActionType.INSERT);
                    }
                    break;
            }

            base.px_ProcessAction(pFunctionCd, pActionType, pParam);
        }

        private void OnNextAgentPhotoCommand() {
            if (__curAgentPhotoIndex + 1 == UcPhotoVMLst.Count)
                __curAgentPhotoIndex = 0;
            else
                __curAgentPhotoIndex++;
            UcPhotoVM = UcPhotoVMLst[__curAgentPhotoIndex];
            RaisePropertyChanged("wNumOfPhoto");
        }

        private void OnPreAgentPhotoCommand() {
            if (__curAgentPhotoIndex - 1 < 0)
                __curAgentPhotoIndex = 4;
            else
                __curAgentPhotoIndex--;
            UcPhotoVM = UcPhotoVMLst[__curAgentPhotoIndex];
            RaisePropertyChanged("wNumOfPhoto");
        }
        private void OnSearchTypeCommand(string pAgentCodeIn) {
            CreatePopup(
                typeof(CreditControl.Popup.View.PopupByCageItemView), "",
                new ModelBase() { bAgentCodeIn = pAgentCodeIn, bMsg = "AgentCredit" },
                true,
                ActionType.NONE);
        }
        #endregion Command Function


        private void Check_Detail(string DetailTitle) {
            if (CreditControlAgent == null)
                return;

            switch (DetailTitle) {
                // 個人資料
                case "PERSONALSTATUS":
                    IsShowPersionalStatus = !IsShowPersionalStatus;
                    break;

                case "RETURNRECORDS":
                    IsShowReturnRecords = !IsShowReturnRecords;
                    if (IsShowReturnRecords) {
                        Load_ReturnInfo(_SelectedAgentCodeIn);

                        //CreditStatusUnHidenVis = Visibility.Visible;
                        //CreditStatusHidenVis = Visibility.Visible;
                        MarkerReturnUnHidenVis = Visibility.Visible; ;
                        MarkerReturnHidenVis = Visibility.Collapsed;
                        ReturnScrollVis = ScrollBarVisibility.Disabled;
                        ReturnPanelHeight = "8";


                    }
                    break;

                // 批額資料
                case "CREDITSTATUS":
                    IsShowCreditStatus = !IsShowCreditStatus;

                    if (IsShowCreditStatus) {
                        Load_CreditInfo(_SelectedAgentCodeIn);

                        CreditStatusUnHidenVis = Visibility.Visible;
                        CreditStatusHidenVis = Visibility.Collapsed;
                        PanelHeight = "70";

                    }
                    break;

                // 轉碼
                case "ROLLINGSTATUS":
                    IsShowRollingStatus = !IsShowRollingStatus;
                    break;

                // 聯絡資料
                case "CONTACTSTATUS":
                    IsContactStatus = !IsContactStatus;
                    break;

                // 數據分析
                case "DATAANALYSISSTATUS":
                    IsDataAnalysisStatus = !IsDataAnalysisStatus;
                    break;
            }
        }

        public void ClearData() {
            // reset UI
            IsShowPersionalStatus = false;
            IsShowReturnRecords = false;
            IsShowCreditStatus = false;
            IsShowRollingStatus = false;
            IsContactStatus = false;
            IsDataAnalysisStatus = false;
            AgentTreeData = null;
            CreditControlAgent = null;
            RelateAgentData = null;
            RelateAgent_OtherData = null;
            CreditExpiryDate = string.Empty;
            ReturnMarkerInfoAgentCreateDate = string.Empty;
            ReturnMarkerInfoString = string.Empty;
            //CreditApproveDate = string.Empty;

            CreditStatusUnHidenVis = Visibility.Visible;
            CreditStatusHidenVis = Visibility.Collapsed;
            MarkerReturnUnHidenVis = Visibility.Visible;
            MarkerReturnHidenVis = Visibility.Collapsed;
            ReturnScrollVis = ScrollBarVisibility.Disabled;

            PanelHeight = "70";
            ReturnPanelHeight = "8";

            Load_LabelDisplay("0");
        }

        private void Load_LabelDisplay(string pAgentCodeIn) {
            UcAgentLabelVM.wType = "CREDITCONTROL";
            UcAgentLabelVM.wAgentCodeIn = pAgentCodeIn;
        }

        private void Set_Label(String pLabel) {
            if (string.IsNullOrEmpty(pLabel))
                return;

            foreach (string wLabelKey in pLabel.Split(',')) {
                if (LabelItemSource.Where(q => q.Key == wLabelKey).Any()) {
                    LabelItemSource.Where(q => q.Key == wLabelKey).FirstOrDefault().IsSelected = true;
                }
            }
        }
        #endregion


        private void SetMarkerReturnHiden() {
            if (MarkerReturnUnHidenVis == Visibility.Visible) {
                MarkerReturnUnHidenVis = Visibility.Collapsed;
                MarkerReturnHidenVis = Visibility.Visible;
                ReturnScrollVis = ScrollBarVisibility.Visible;
                ReturnPanelHeight = "300";


            } else {
                MarkerReturnUnHidenVis = Visibility.Visible;
                MarkerReturnHidenVis = Visibility.Collapsed;
                ReturnScrollVis = ScrollBarVisibility.Disabled;
                ReturnPanelHeight = "8";


            }
        }

        private void SetCreditStatusHiden() {
            if (CreditStatusUnHidenVis == Visibility.Visible) {
                CreditStatusUnHidenVis = Visibility.Collapsed;
                CreditStatusHidenVis = Visibility.Visible;
                PanelHeight = "600";


            } else {
                CreditStatusUnHidenVis = Visibility.Visible;
                CreditStatusHidenVis = Visibility.Collapsed;
                PanelHeight = "70";


            }
        }

        private void OnDialCommand(object pRecord) {
            GetCreditControl_AgentAuthResult AgentAuthResult = (GetCreditControl_AgentAuthResult)pRecord;
            bool rtnResult = false;
            if (AgentAuthResult.wAuthIdentity == "MDBOSS") {
                ShowMessage(DialogType.Error, Lang.msgErrFail + "\r\n" + Lang.txtMDBoss);
            } else {
                rtnResult = CreatePopup(typeof(RollsMary.Base.View.Popup.PopupIVRView), "ChnageIVRPWD", new RollsMary.Base.Model.ActionByModel() {
                    IVRType = IVRType.CALL_AGENT,
                    pAgentCodeIn = AgentAuthResult.wAgentCodeIn
                });
                if (rtnResult)
                    base.Run_CloseCommand(PopupResultType.Success);
            }
        }

        #region Cust Class
        public class CreaditMarkerAnalysis {
            public int wExpireCount { get; set; } //所有過期次數
            public int wLstThreeMthExpireCount { get; set; }//三個月過期次數
            public string wExpireProportion { get; set; }//所有過期比例
            public string wLstThreeMthProportion { get; set; }//三個月過期比例
            public string wAvgExpireDayProportion { get; set; }//平均所有過期天數
            public string wAvgLstThreeMthDayProportion { get; set; }//平均三個月過期天數
            public string wAvgExpireAmtProportion { get; set; }//平均所有過期金額比例
            public string wAvgLstThreeMthAntProportion { get; set; }//平均三個月過期金額比例
            public int wMixExpireDay { get; set; }//所有最長天期
            public int wLstThreeMixExpireDay { get; set; }//三個月最長天期
            public int wLstMarkerDay { get; set; }//有額度而無用的天數
            //最後開工時間及金額
            public DateTime wLstMarkerDate { get; set; }
            public string wLstMarkerCurrCode { get; set; }
            public decimal wLstMarkerAmt { get; set; }
        }

        private string Convert_10K(decimal? pvalue) {
            return ((decimal)__converter_10K.Convert(pvalue ?? 0, null, null, null)).ToString(Share.Global.Constants.ConstantString.STR_AMT_FORMAT);
        }
        #endregion
    }

    public class AgentFollowListItem {
        public UcAgentFollowViewModel UcAgentFollowVM { get; set; }
    }
}
