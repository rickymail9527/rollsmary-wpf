using GalaSoft.MvvmLight.CommandWpf;
using GalaSoft.MvvmLight.Messaging;
using Microsoft.Win32;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Model;
using RollsMary.Agent.View;
using RollsMary.Agent.ViewModel.UserControls;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.IO;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Imaging;
namespace RollsMary.Agent.ViewModel.CRMDashboard {
    public class CRMDashboardAgentIdentityViewModel : RollsMary.Agent.ViewModel.UserControls.UcPopUpControlViewModel {

        public override void Cleanup() {
            if (__ucAgentApplicationVM != null) {
                __ucAgentApplicationVM.Cleanup();
            }
            if (__ucAgentIDVM != null) {
                __ucAgentIDVM.Cleanup();
            }
            if (__UcAgentLabelMDViewModel != null) {
                __UcAgentLabelMDViewModel.Cleanup();
            }
            if (__ucAgentPassportVM != null) {
                __ucAgentPassportVM.Cleanup();
            }
            if (__ucAgentPhotoVM != null) {
                __ucAgentPhotoVM.Cleanup();
            }
            if (__ucAgentSignatureVM != null) {
                __ucAgentSignatureVM.Cleanup();
            }
            if (__ucCustPhotoVM != null) {
                __ucCustPhotoVM.Cleanup();
            }
            if (__ucPhotoVM != null) {
                __ucPhotoVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CRMDashboardAgentIdentityViewModel>(TypeKey);
        }

        #region private properties


        private AuthorizedModel __Authorized = null;

        private Service.IAgentRepository __repository;
        private ModelBase __checkActionCodeParam;
        private int __curAgentPhotoIndex = 0;

        public RelayCommand<object> ShowAgentIdentifyPanel_Command { get; private set; }
        public RelayCommand AddNewAgentRemarkHisCommand { get; private set; }
        public RelayCommand AddNewAgentDocCommand { get; private set; }
        public RelayCommand NextAgentPhotoCommand { get; private set; }
        public RelayCommand PreAgentPhotoCommand { get; private set; }
        public RelayCommand<GetDocumentByRefRidResult> DeleteAgentDocCommand { get; private set; }
        //public RelayCommand<object> PopPageCommand { get; private set; }
        #endregion private properties


        public CRMDashboardAgentIdentityViewModel(Service.IAgentRepository pRepository) {
            __repository = pRepository;

            ShowAgentIdentifyPanel_Command = new RelayCommand<object>((param) => Check_Detail(param as string));
            AddNewAgentRemarkHisCommand = new RelayCommand(OnAddNewAgentRemarkHisCommand);
            AddNewAgentDocCommand = new RelayCommand(OnAddNewAgentDocCommand);
            DeleteAgentDocCommand = new RelayCommand<GetDocumentByRefRidResult>(OnDeleteAgentDocCommand);
            NextAgentPhotoCommand = new RelayCommand(OnNextAgentPhotoCommand);
            PreAgentPhotoCommand = new RelayCommand(OnPreAgentPhotoCommand);
            //PopPageCommand = new RelayCommand<object>((param) => Pop_Page(param));
            this.PropertyChanged += CRMDashboardAgentIdentityViewModel_PropertyChanged;
        }

        private void CRMDashboardAgentIdentityViewModel_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wAgentCodeIn") {
                UcAgentLabelMDViewModel.wAgentCodeIn = this.wAgentCodeIn;
            }
        }

        #region commands
        private ICommand _editCustomerCommand;

        public ICommand EditCustomerCommand {
            get {
                if (_editCustomerCommand == null) {
                    _editCustomerCommand = new RelayCommand<object>(EditCustomer);
                }
                return _editCustomerCommand;
            }
        }

        #endregion commands

        #region getters and setters



        private bool __IsShowAgentData = false;
        public bool IsShowAgentData { get { return __IsShowAgentData; } set { Set(() => IsShowAgentData, ref __IsShowAgentData, value); } }

        private bool __IsShowAgentRemarkHisDtl = false;
        public bool IsShowAgentRemarkHisDtl { get { return __IsShowAgentRemarkHisDtl; } set { Set(() => IsShowAgentRemarkHisDtl, ref __IsShowAgentRemarkHisDtl, value); } }

        private bool __IsShowAgentMemberCard = false;
        public bool IsShowAgentMemberCard { get { return __IsShowAgentMemberCard; } set { Set(() => IsShowAgentMemberCard, ref __IsShowAgentMemberCard, value); } }

        private bool __IsShowAgentRelateCustomer = false;
        public bool IsShowAgentRelateCustomer { get { return __IsShowAgentRelateCustomer; } set { Set(() => IsShowAgentRelateCustomer, ref __IsShowAgentRelateCustomer, value); } }

        private bool __IsShowAgentLevel = false;
        public bool IsShowAgentLevel { get { return __IsShowAgentLevel; } set { Set(() => IsShowAgentLevel, ref __IsShowAgentLevel, value); } }

        private bool __IsShowAgentDoc = false;
        public bool IsShowAgentDoc { get { return __IsShowAgentDoc; } set { Set(() => IsShowAgentDoc, ref __IsShowAgentDoc, value); } }

        private ObservableCollection<GetCustomer_UserControlResult> __customerDataList_All = new ObservableCollection<GetCustomer_UserControlResult>();
        public ObservableCollection<GetCustomer_UserControlResult> CustomerDataList_All {
            get { return __customerDataList_All; }
            set {
                Set(() => CustomerDataList_All, ref __customerDataList_All, value);
            }
        }

        private ObservableCollection<GetCustomer_UserControlResult> __customerDataList = new ObservableCollection<GetCustomer_UserControlResult>();
        public ObservableCollection<GetCustomer_UserControlResult> CustomerDataList {
            get { return __customerDataList; }
            set {
                SelectedCustItemData = null;
                Set(() => CustomerDataList, ref __customerDataList, value);
                RaisePropertyChanged("FilterCustomerDataList");
            }
        }

        private string __FilterCustName;

        public string FilterCustName {
            get { return __FilterCustName; }
            set {
                Set(() => FilterCustName, ref __FilterCustName, value);
                RaisePropertyChanged("FilterCustomerDataList");
            }
        }

        public ObservableCollection<GetCustomer_UserControlResult> FilterCustomerDataList {
            get {
                SelectedCustItemData = null;
                if (string.IsNullOrEmpty(FilterCustName)) {
                    return CustomerDataList;
                }
                //
                ObservableCollection<GetCustomer_UserControlResult> _list = new ObservableCollection<GetCustomer_UserControlResult>(CustomerDataList_All.Where(c => c.wCustCName.ToLower().Contains(FilterCustName.ToLower())));
                if (_list.Count() > 0) {
                    SelectedCustItemData = _list[0];
                }
                return _list;
            }
        }

        private GetCustomer_UserControlResult __selectedCustItemData = null;
        public GetCustomer_UserControlResult SelectedCustItemData {
            get { return __selectedCustItemData; }
            set {
                Set(() => SelectedCustItemData, ref __selectedCustItemData, value);
                if (__selectedCustItemData != null) {
                    UcCustPhotoVM.wRefRID = __selectedCustItemData.RowID;
                    UcCustPhotoVM.isVisReadOnly = System.Windows.Visibility.Visible;
                    UcCustPhotoVM.wTagDesc = __selectedCustItemData.wCustCName;
                } else {
                    UcCustPhotoVM.wRefRID = null;
                    UcCustPhotoVM.isVisReadOnly = System.Windows.Visibility.Hidden;
                    UcCustPhotoVM.wTagDesc = string.Empty;
                }
            }
        }

        private UcPhotoViewModel __ucCustPhotoVM;

        public UcPhotoViewModel UcCustPhotoVM {
            get {
                if (__ucCustPhotoVM == null) {
                    __ucCustPhotoVM = new UcPhotoViewModel("", FileCategory.CUSTOMER.ToString(), "mCustomer", null, FileType.ID.ToString(), false);
                    __ucCustPhotoVM.borderThickness = 0;
                    __ucCustPhotoVM.ucPhotoWidth = "290";
                    __ucCustPhotoVM.ucPhotoHeight = "215";
                    __ucCustPhotoVM.IsShowDefaultPhoto = true;
                    __ucCustPhotoVM.IsAutoSave = true;
                }
                return __ucCustPhotoVM;
            }
        }

        private string __wAgentCodeIn;
        public string wAgentCodeIn { get { return __wAgentCodeIn; } set { Set(() => wAgentCodeIn, ref __wAgentCodeIn, value); } }

        private UcAgentLabelMDViewModel __UcAgentLabelMDViewModel;
        public UcAgentLabelMDViewModel UcAgentLabelMDViewModel {
            get {
                if (__UcAgentLabelMDViewModel == null) {
                    __UcAgentLabelMDViewModel = new UcAgentLabelMDViewModel();
                    __UcAgentLabelMDViewModel.wFunctionCd = ViewModelCode.CRMDASH_AGENTINFO;
                }
                return __UcAgentLabelMDViewModel;
            }
        }

        private bool __IsCustomerBusy;

        public bool IsCustomerBusy {
            get { return __IsCustomerBusy; }
            set { Set(() => IsCustomerBusy, ref __IsCustomerBusy, value); }
        }

        private bool __IsMemberCardBusy;

        public bool IsMemberCardBusy {
            get { return __IsMemberCardBusy; }
            set { Set(() => IsMemberCardBusy, ref __IsMemberCardBusy, value); }
        }

        private bool __IsAgentInfoBusy;

        public bool IsAgentInfoBusy {
            get { return __IsAgentInfoBusy; }
            set { Set(() => IsAgentInfoBusy, ref __IsAgentInfoBusy, value); }
        }

        private List<AgentLevel> __AgentLevelList;
        public List<AgentLevel> AgentLevelList {
            get { return __AgentLevelList; }
            set { Set(() => AgentLevelList, ref __AgentLevelList, value); }
        }


        private ObservableCollection<GetAgentCardInfoResult> __agentCardInfoDataList = new ObservableCollection<GetAgentCardInfoResult>();
        public ObservableCollection<GetAgentCardInfoResult> AgentCardInfoDataList {
            get { return __agentCardInfoDataList; }
            private set {
                Set(() => AgentCardInfoDataList, ref __agentCardInfoDataList, value);
            }
        }

        private UcPagerViewModel _AgentCard_UcPagerVM;

        public UcPagerViewModel AgentCard_UcPagerVM {
            get {
                if (_AgentCard_UcPagerVM == null) {
                    _AgentCard_UcPagerVM = new UcPagerViewModel();
                    _AgentCard_UcPagerVM.PropertyChanged += _AgentCard_UcPagerVM_PropertyChanged;
                }
                return _AgentCard_UcPagerVM;
            }
        }



        private RollsMary.Base.ViewModel.UserControls.UcDateViewModel _UcMCardDateVM;

        public RollsMary.Base.ViewModel.UserControls.UcDateViewModel UcMCardDateVM {
            get {
                if (_UcMCardDateVM == null) {
                    _UcMCardDateVM = new UcDateViewModel();
                    _UcMCardDateVM.IsShowDate = false;
                    _UcMCardDateVM.IsShowYear = false;
                    _UcMCardDateVM.IsShowYearMth = true;
                    if (!String.IsNullOrWhiteSpace(LoginInfo.wPeriodCodeIn)) {
                        var array = LoginInfo.wPeriodCodeIn.Split('_');
                        if (array.Length > 1) {
                            _UcMCardDateVM.wYearMth = array[1];
                        }
                    } else {
                        _UcMCardDateVM.wYearMth = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATE_YEARMTH);
                    }
                }
                return _UcMCardDateVM;
            }
        }

        //戶口備註

        private ObservableCollection<Option> _remarkForFuncOptLst;

        public ObservableCollection<Option> RemarkForFuncOptLst {
            get {
                if (_remarkForFuncOptLst == null) {
                    _remarkForFuncOptLst = new ObservableCollection<Option>(Share.Global.OptionLst.RemarkForFuncOptLst.Options);
                }
                return _remarkForFuncOptLst;
            }
        }

        private ObservableCollection<Option> _remarkForLocationOptLst;

        public ObservableCollection<Option> RemarkForLocationOptLst {
            get {
                if (_remarkForLocationOptLst == null) {
                    _remarkForLocationOptLst = new ObservableCollection<Option>(Share.Global.OptionLst.DepartmentLst.Options);
                }
                return _remarkForLocationOptLst;
            }
        }

        private bool __IsAgentRemarkBusy;
        public bool IsAgentRemarkBusy {
            get { return __IsAgentRemarkBusy; }
            set { Set(() => IsAgentRemarkBusy, ref __IsAgentRemarkBusy, value); }
        }

        private GetAgentByAgentCodeRt __getAgentByAgentCodeRt = new GetAgentByAgentCodeRt();
        public GetAgentByAgentCodeRt GetAgentByAgentCodeRt {
            get { return __getAgentByAgentCodeRt; }
            private set {
                Set(() => GetAgentByAgentCodeRt, ref __getAgentByAgentCodeRt, value);
            }
        }

        private string __FilterRemark;

        public string FilterRemark {
            get { return __FilterRemark; }
            set {
                Set(() => FilterRemark, ref __FilterRemark, value);
                RaisePropertyChanged("AgentRemarkHisForAgentSummayDataList");
            }
        }

        private ObservableCollection<GetAgentRemarkHisForAgentSummayResult> __agentRemarkHisForAgentSummayDataList = new ObservableCollection<GetAgentRemarkHisForAgentSummayResult>();
        public ObservableCollection<GetAgentRemarkHisForAgentSummayResult> AgentRemarkHisForAgentSummayDataList {
            get {
                if (string.IsNullOrEmpty(FilterRemark))
                    return __agentRemarkHisForAgentSummayDataList;
                else {
                    ObservableCollection<GetAgentRemarkHisForAgentSummayResult> _lst;
                    _lst = new ObservableCollection<GetAgentRemarkHisForAgentSummayResult>(__agentRemarkHisForAgentSummayDataList.Where(e => e.wRemark.ToLower().Contains(FilterRemark.ToLower())));
                    return _lst;
                }
            }
            private set {
                Set(() => AgentRemarkHisForAgentSummayDataList, ref __agentRemarkHisForAgentSummayDataList, value);
            }
        }

        private List<GetAgentIdentityLstResult> AgentIdentityLstData = new List<GetAgentIdentityLstResult>();

        private string __FilterDocFileType;

        public string FilterDocFileType {
            get { return __FilterDocFileType; }
            set {
                Set(() => FilterDocFileType, ref __FilterDocFileType, value);
                RaisePropertyChanged("AgentDocList");
            }
        }

        private ICommand __RemarkHisListCommand;

        public ICommand RemarkHisListCommand {
            get {
                if (__RemarkHisListCommand == null) {
                    __RemarkHisListCommand = new RelayCommand(OnRemarkHisListCommand);
                }
                return __RemarkHisListCommand;
            }
        }

        private ICommand _editRemarkHisGrid;

        public ICommand editRemarkHisGrid {
            get {
                if (_editRemarkHisGrid == null) {
                    _editRemarkHisGrid = new RelayCommand<object>((param) => EditRemarkHisData(param));
                }
                return _editRemarkHisGrid;
            }
        }
        private ICommand _remarkHisSelectedChanged;

        public ICommand RemarkHisSelectedChanged {
            get {
                if (_remarkHisSelectedChanged == null) {
                    _remarkHisSelectedChanged = new RelayCommand(() => OnRemarkHisSelectedChangedData());
                }
                return _remarkHisSelectedChanged;
            }
        }

        private bool __IsAgentDocChangePhoto = false;

        public bool IsAgentDocChangePhoto {
            get { return __IsAgentDocChangePhoto; }
            set { Set(() => IsAgentDocChangePhoto, ref __IsAgentDocChangePhoto, value); }
        }

        private bool __IsAgentDocChangePassport = false;

        public bool IsAgentDocChangePassport {
            get { return __IsAgentDocChangePassport; }
            set { Set(() => IsAgentDocChangePassport, ref __IsAgentDocChangePassport, value); }
        }

        private bool __IsAgentDocChangeID = false;

        public bool IsAgentDocChangeID {
            get { return __IsAgentDocChangeID; }
            set { Set(() => IsAgentDocChangeID, ref __IsAgentDocChangeID, value); }
        }

        private bool __IsAgentDocChangeApplicaion = false;

        public bool IsAgentDocChangeApplicaion {
            get { return __IsAgentDocChangeApplicaion; }
            set { Set(() => IsAgentDocChangeApplicaion, ref __IsAgentDocChangeApplicaion, value); }
        }

        private bool __IsAgentDocChangeSignature = false;

        public bool IsAgentDocChangeSignature {
            get { return __IsAgentDocChangeSignature; }
            set { Set(() => IsAgentDocChangeSignature, ref __IsAgentDocChangeSignature, value); }
        }

        private UcPhotoViewModel __ucAgentPhotoVM;

        public UcPhotoViewModel UcAgentPhotoVM {
            get {
                if (__ucAgentPhotoVM == null) {
                    __ucAgentPhotoVM = new UcPhotoViewModel(Lang.txtUploadPhoto, FileCategory.AGENT.ToString(), "mAgent", null, FileType.PHOTO.ToString(), false);
                    __ucAgentPhotoVM.borderThickness = 0;
                    __ucAgentPhotoVM.IsShowDefaultPhoto = true;
                    __ucAgentPhotoVM.PropertyChanged += _UcAgentPhotoVM_PropertyChanged;
                }
                return __ucAgentPhotoVM;
            }
        }

        private void _UcAgentPhotoVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wPhoto" && UcAgentPhotoVM.wPhoto != null) {
                if (!IsAgentDocChangePhoto) {
                    IsShowAgentDoc = false;
                }
                IsAgentDocChangePhoto = false;
            }
        }

        private UcPhotoViewModel __ucAgentIDVM;

        public UcPhotoViewModel UcAgentIDVM {
            get {
                if (__ucAgentIDVM == null) {
                    __ucAgentIDVM = new UcPhotoViewModel(Lang.txtUploadID, FileCategory.AGENT.ToString(), "mAgent", null, FileType.ID.ToString(), false);
                    __ucAgentIDVM.borderThickness = 0;
                    __ucAgentIDVM.IsShowDefaultPhoto = true;
                    __ucAgentIDVM.PropertyChanged += _UcAgentIDVM_PropertyChanged;
                }
                return __ucAgentIDVM;
            }
        }

        private void _UcAgentIDVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wPhoto" && UcAgentIDVM.wPhoto != null) {
                if (!IsAgentDocChangeID) {
                    IsShowAgentDoc = false;
                }
                IsAgentDocChangeID = false;
            }
        }

        private UcPhotoViewModel __ucAgentPassportVM;

        public UcPhotoViewModel UcAgentPassportVM {
            get {
                if (__ucAgentPassportVM == null) {
                    __ucAgentPassportVM = new UcPhotoViewModel(Lang.txtUploadPassport, FileCategory.AGENT.ToString(), "mAgent", null, FileType.PASSPORT.ToString(), false);
                    __ucAgentPassportVM.borderThickness = 0;
                    __ucAgentPassportVM.IsShowDefaultPhoto = true;
                    __ucAgentPassportVM.PropertyChanged += _UcAgentPassportVM_PropertyChanged;
                }
                return __ucAgentPassportVM;
            }
        }

        private void _UcAgentPassportVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wPhoto" && UcAgentPassportVM.wPhoto != null) {
                if (!IsAgentDocChangePassport) {
                    IsShowAgentDoc = false;
                }
                IsAgentDocChangePassport = false;
            }
        }

        private UcPhotoViewModel __ucAgentApplicationVM;

        public UcPhotoViewModel UcAgentApplicationVM {
            get {
                if (__ucAgentApplicationVM == null) {
                    __ucAgentApplicationVM = new UcPhotoViewModel(Lang.txtUploadAppForm, FileCategory.AGENT.ToString(), "mAgent", null, FileType.APPLICATION.ToString(), false);
                    __ucAgentApplicationVM.borderThickness = 0;
                    __ucAgentApplicationVM.IsShowDefaultPhoto = true;
                    __ucAgentApplicationVM.PropertyChanged += _UcAgentApplicationVM_PropertyChanged;
                }
                return __ucAgentApplicationVM;
            }
        }

        private void _UcAgentApplicationVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wPhoto" && UcAgentApplicationVM.wPhoto != null) {
                if (!IsAgentDocChangeApplicaion) {
                    IsShowAgentDoc = false;
                }
                IsAgentDocChangeApplicaion = false;
            }
        }

        private UcPhotoViewModel __ucAgentSignatureVM;

        public UcPhotoViewModel UcAgentSignatureVM {
            get {
                if (__ucAgentSignatureVM == null) {
                    __ucAgentSignatureVM = new UcPhotoViewModel(Lang.txtUploadSignature, FileCategory.AGENT.ToString(), "mAgent", null, FileType.SIGNATURE.ToString(), false);
                    __ucAgentSignatureVM.borderThickness = 0;
                    __ucAgentSignatureVM.IsShowDefaultPhoto = true;
                    __ucAgentSignatureVM.PropertyChanged += _UcAgentSignatureVM_PropertyChanged;
                }
                return __ucAgentSignatureVM;
            }
        }

        private void _UcAgentSignatureVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wPhoto" && UcAgentSignatureVM.wPhoto != null) {
                if (!IsAgentDocChangeSignature) {
                    IsShowAgentDoc = false;
                }
                IsAgentDocChangeSignature = false;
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

        //Application  Signature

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

        //public bool IsBusy {
        //    get {
        //        return __isBusy;
        //    }
        //    set {
        //        Set(() => IsBusy, ref __isBusy, value);
        //        Variable.TypeKeyIsBusyDict[this.TypeKey] = value;
        //        TypeKey = TypeKey;
        //        Variable.OnGlobalPropertyChanged(Variable.Type.TypeKeyIsBusy.ToString());
        //    }
        //}

        private bool __IsAgentDocBusy;

        public bool IsAgentDocBusy {
            get { return __IsAgentDocBusy; }
            set { Set(() => IsAgentDocBusy, ref __IsAgentDocBusy, value); }
        }

        //戶口文件
        private string __FilterDocRemark;

        public string FilterDocRemark {
            get { return __FilterDocRemark; }
            set {
                Set(() => FilterDocRemark, ref __FilterDocRemark, value);
                RaisePropertyChanged("AgentDocList");
            }
        }

        private ObservableCollection<GetDocumentByRefRidResult> __agentDocList = new ObservableCollection<GetDocumentByRefRidResult>();
        public ObservableCollection<GetDocumentByRefRidResult> AgentDocList {
            get {
                ObservableCollection<GetDocumentByRefRidResult> _lst;
                _lst = new ObservableCollection<GetDocumentByRefRidResult>(__agentDocList.Where(e => (String.IsNullOrEmpty(FilterDocRemark) || e.wDesc.ToLower().Contains(FilterDocRemark.ToLower())) && (String.IsNullOrEmpty(FilterDocFileType)) || e.wType == FilterDocFileType));
                return _lst;
            }
            private set {
                Set(() => AgentDocList, ref __agentDocList, value);
            }
        }

        public ImageBrush __SelectedDocImage;

        public ImageBrush SelectedDocImage {
            get { return __SelectedDocImage; }
            private set {
                Set(() => SelectedDocImage, ref __SelectedDocImage, value);
            }
        }

        public string __DocImageErrorMsg;

        public string DocImageErrorMsg {
            get { return __DocImageErrorMsg; }
            private set {
                Set(() => DocImageErrorMsg, ref __DocImageErrorMsg, value);
            }
        }


        private static readonly string[] __DocExt = new string[] { "jpg", "jpeg", "png" };
        public GetDocumentByRefRidResult __SelectedAgentDoc;

        public GetDocumentByRefRidResult SelectedAgentDoc {
            get { return __SelectedAgentDoc; }
            set {
                Set(() => SelectedAgentDoc, ref __SelectedAgentDoc, value);
                SelectedDocImage = null;
                if (value != null && __DocExt.Contains((value.wDocExt ?? ""))) {
                    var _image = new BitmapImage();
                    try {
                        using (var _ms = new MemoryStream(value.wFileData.Bytes)) {
                            _image.BeginInit();
                            _image.CacheOption = BitmapCacheOption.OnLoad; // here
                            _image.StreamSource = _ms;
                            _image.EndInit();
                            SelectedDocImage = new ImageBrush();
                            SelectedDocImage.ImageSource = _image;
                            DocImageErrorMsg = "";
                        }
                    } catch (NotSupportedException) {
                        DocImageErrorMsg = Lang.global_msgNoPreview;
                    }
                } else {
                    DocImageErrorMsg = Lang.global_msgNoPreview;
                }
            }
        }



        private ICommand _downLoadAgentDocCommand;

        public ICommand DownLoadAgentDocCommand {
            get {
                if (_downLoadAgentDocCommand == null) {
                    _downLoadAgentDocCommand = new RelayCommand<GetDocumentByRefRidResult>((param) => OnDownLoadAgentDocCommand(param));
                }
                return _downLoadAgentDocCommand;
            }
        }

        private string __wNumOfPhoto;

        public string wNumOfPhoto {
            get {
                __wNumOfPhoto = (__curAgentPhotoIndex + 1) + " / 5";
                return __wNumOfPhoto;
            }
        }

        private bool __showUpLvlShare = true;

        public bool ShowUpLvlShare {
            get { return __showUpLvlShare; }
            set { Set(() => ShowUpLvlShare, ref __showUpLvlShare, value); }
        }

        private bool __showUpLvlShareInt = true;

        public bool ShowUpLvlShareInt {
            get { return __showUpLvlShareInt; }
            set { Set(() => ShowUpLvlShareInt, ref __showUpLvlShareInt, value); }
        }

        private bool __showUpLvlNew = true;

        public bool ShowUpLvlNew {
            get { return __showUpLvlNew; }
            set { Set(() => ShowUpLvlNew, ref __showUpLvlNew, value); }
        }

        private bool __showUpLvlHighDeposit = true;

        public bool ShowUpLvlHighDeposit {
            get { return __showUpLvlHighDeposit; }
            set { Set(() => ShowUpLvlHighDeposit, ref __showUpLvlHighDeposit, value); }
        }

        /// <summary>
        /// Account Type
        /// </summary>
        private bool __showAccountType = true;

        public bool ShowAccountType {
            get { return __showAccountType; }
            set { Set(() => ShowAccountType, ref __showAccountType, value); }
        }

        /// <summary>
        /// Account Type -- Share
        /// </summary>
        private bool __showShare = true;

        public bool ShowShare {
            get { return __showShare; }
            set { Set(() => ShowShare, ref __showShare, value); }
        }

        /// <summary>
        /// Account Type -- ShareInt
        /// </summary>
        private bool __showShareInt = true;

        public bool ShowShareInt {
            get { return __showShareInt; }
            set { Set(() => ShowShareInt, ref __showShareInt, value); }
        }

        /// <summary>
        /// Account Type -- New
        /// </summary>
        private bool __showNew = true;

        public bool ShowNew {
            get { return __showNew; }
            set { Set(() => ShowNew, ref __showNew, value); }
        }

        private bool __showMarketLevelType = true;

        public bool ShowMarketLevelType {
            get { return __showMarketLevelType; }
            set { Set(() => ShowMarketLevelType, ref __showMarketLevelType, value); }
        }

        /// <summary>
        /// Account Type -- High Deposit
        /// </summary>
        private bool __showHighDeposit = true;

        public bool ShowHighDeposit {
            get { return __showHighDeposit; }
            set { Set(() => ShowHighDeposit, ref __showHighDeposit, value); }
        }

        private bool __showLevelType = true;

        public bool ShowLevelType {
            get { return __showLevelType; }
            set { Set(() => ShowLevelType, ref __showLevelType, value); }
        }

        private bool __showAgentType = true;

        public bool ShowAgentType {
            get { return __showAgentType; }
            set { Set(() => ShowAgentType, ref __showAgentType, value); }
        }

        private bool __showAgentTypeV2 = true;

        public bool ShowAgentTypeV2 {
            get { return __showAgentTypeV2; }
            set { Set(() => ShowAgentTypeV2, ref __showAgentTypeV2, value); }
        }

        private bool __showPatron = true;

        public bool ShowPatron {
            get { return __showPatron; }
            set { Set(() => ShowPatron, ref __showPatron, value); }
        }

        private bool __showCelebrity = true;

        public bool ShowCelebrity {
            get { return __showCelebrity; }
            set { Set(() => ShowCelebrity, ref __showCelebrity, value); }
        }

        private bool __showSpecialAcct = true;

        public bool ShowSpecialAcct {
            get { return __showSpecialAcct; }
            set { Set(() => ShowSpecialAcct, ref __showSpecialAcct, value); }
        }

        private GetAgentSummaryRt __getAgentSummaryRt = new GetAgentSummaryRt();

        public GetAgentSummaryRt GetAgentSummaryRt {
            get { return __getAgentSummaryRt; }
            private set {
                Set(() => GetAgentSummaryRt, ref __getAgentSummaryRt, value);
            }
        }


        private GetAgentSummaryResult __agentSummaryData = new GetAgentSummaryResult();

        public GetAgentSummaryResult AgentSummaryData {
            get {
                if (__agentSummaryData == null)
                    __agentSummaryData = new GetAgentSummaryResult();

                return __agentSummaryData;
            }
            private set {
                Set(() => AgentSummaryData, ref __agentSummaryData, value);

                if (value != null) {
                    Load_AgentIdentity();

                    ShowUpLvlShare = value.wUpLvCapitalAmt > 0;
                    ShowUpLvlShareInt = value.wUpLvMthInterestAmt > 0;
                    ShowUpLvlNew = System.DateTime.UtcNow.AddHours(8).Subtract((value.wUpLvCreateDate ?? DateTime.Now)).Days < 15;
                    ShowUpLvlHighDeposit = (value.wUpLvStoreCashChip + value.wMthInterestAmt) >= 10000000;
                    ShowAccountType = !string.IsNullOrEmpty(value.wAccountType);
                    ShowShare = (value.wCapitalAmt > 0);
                    ShowShareInt = (value.wMthInterestAmt > 0);
                    ShowNew = (System.DateTime.UtcNow.AddHours(8).Subtract(value.wCreateDate).Days < 15);
                    ShowHighDeposit = ((value.wGrpTotAmt_Cash + value.wMthInterestAmt) >= 10000000);
                    ShowMarketLevelType = (value.wMarketLevelType != "EMPTY");
                    ShowLevelType = (!string.IsNullOrEmpty(value.wLevelType));
                    ShowAgentType = (!string.IsNullOrEmpty(value.wAgentType));
                    ShowAgentTypeV2 = (SysInfo.GetLoginInfoSysParam("IS_AGENTTYPE_V2", "") == "Y");
                    ShowPatron = (value.wIsPatron == 'Y');
                    if (value.wHasIVRPwd == "N") {
                        ShowMessage(DialogType.Caution, Lang.msgInfoAgentHasNoIVRPwd);
                    }
                    //ShowAgentRating = (value.IsShowAgentRatingInfo == true)

                    Messenger.Default.Send(new Base.Model.AgentNavigateHistoryRefreshMessage {
                        pAgentCode = AgentSummaryData.wAgentCode
                    });
                }
            }
        }

        private List<GetAgentFollowGroupDetailResult> __MainResponseStaffLst = new List<GetAgentFollowGroupDetailResult>();
        public List<GetAgentFollowGroupDetailResult> MainResponseStaffLst {
            get {
                return __MainResponseStaffLst;
            }
            private set {
                Set(() => MainResponseStaffLst, ref __MainResponseStaffLst, value);
            }
        }

        private List<GetAgentFollowGroupDetailResult> __BdGroupLst = new List<GetAgentFollowGroupDetailResult>();
        public List<GetAgentFollowGroupDetailResult> BdGroupLst {
            get {
                return __BdGroupLst;
            }
            private set {
                Set(() => BdGroupLst, ref __BdGroupLst, value);
            }
        }
        private List<GetAgentFollowGroupDetailResult> __MarketResponseStaffLst = new List<GetAgentFollowGroupDetailResult>();
        public List<GetAgentFollowGroupDetailResult> MarketResponseStaffLst {
            get {
                return __MarketResponseStaffLst;
            }
            private set {
                Set(() => MarketResponseStaffLst, ref __MarketResponseStaffLst, value);
            }
        }
        private List<GetAgentFollowGroupDetailResult> __OverseaResponseStaffLst = new List<GetAgentFollowGroupDetailResult>();
        public List<GetAgentFollowGroupDetailResult> OverseaResponseStaffLst {
            get {
                return __OverseaResponseStaffLst;
            }
            private set {
                Set(() => OverseaResponseStaffLst, ref __OverseaResponseStaffLst, value);
            }
        }

        private ObservableCollection<GetAgentSummary_AgentAuthResult> __agentAuthByCodeInDataList = new ObservableCollection<GetAgentSummary_AgentAuthResult>();
        public ObservableCollection<GetAgentSummary_AgentAuthResult> AgentAuthByCodeInDataList {
            get { return __agentAuthByCodeInDataList; }
            private set {
                Set(() => AgentAuthByCodeInDataList, ref __agentAuthByCodeInDataList, value);
            }
        }



        private Visibility _VisAgentAuth = Visibility.Collapsed;
        public Visibility VisAgentAuth { get { return _VisAgentAuth; } set { Set(() => VisAgentAuth, ref _VisAgentAuth, value); } }

        private GetAgentTypeRatioRp __agentTypeRatioRp = new GetAgentTypeRatioRp();

        private ObservableCollection<GetAgentTypeRatioResult> __agentTypeRatioList = new ObservableCollection<GetAgentTypeRatioResult>();
        public ObservableCollection<GetAgentTypeRatioResult> AgentTypeRatioList {
            get { return __agentTypeRatioList; }
            set {
                Set(() => AgentTypeRatioList, ref __agentTypeRatioList, value);
            }
        }

        private int __wAgentCountRatio = 0;

        public int wAgentCountRatio {
            get { return __wAgentCountRatio; }
            set {
                Set(() => wAgentCountRatio, ref __wAgentCountRatio, value);
            }
        }

        private int __wGamblersCountRatio = 0;

        public int wGamblersCountRatio {
            get { return __wGamblersCountRatio; }
            set {
                Set(() => wGamblersCountRatio, ref __wGamblersCountRatio, value);
            }
        }

        private int __wAgentCapitalRatio = 0;

        public int wAgentCapitalRatio {
            get { return __wAgentCapitalRatio; }
            set {
                Set(() => wAgentCapitalRatio, ref __wAgentCapitalRatio, value);
            }
        }

        private int __wGamblersCapitalRatio = 0;

        public int wGamblersCapitalRatio {
            get { return __wGamblersCapitalRatio; }
            set {
                Set(() => wGamblersCapitalRatio, ref __wGamblersCapitalRatio, value);
            }
        }

        private string __wAgentTypeV2;

        public string wAgentTypeV2 {
            get { return __wAgentTypeV2; }
            set {
                Set(() => wAgentTypeV2, ref __wAgentTypeV2, value);
            }
        }

        private ICommand _editAuthGrid;

        public ICommand editAuthGrid {
            get {
                if (_editAuthGrid == null) {
                    _editAuthGrid = new RelayCommand<object>((param) => EditAuthData(param));
                }
                return _editAuthGrid;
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

        private List<AgentFollowListItem> __AgentFollowVMList = new List<AgentFollowListItem>();
        public List<AgentFollowListItem> AgentFollowVMList {
            get { return __AgentFollowVMList; }
            set {
                Set(() => AgentFollowVMList, ref __AgentFollowVMList, value);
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
        #endregion

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CRMDASH_AGENTINFO;

        }

        //public void LoadCRMDashboardAgentIdentity(GetAgentSummaryRt pGetAgentSummaryRt) {

        //    GetAgentSummaryRt = pGetAgentSummaryRt;





        //}

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                case ViewModelCode.AGENTLST:
                    CreatePage(typeof(AgentDtlView).Module.Name, typeof(AgentDtlView).FullName, "AGENTDTL", pParam, pParam.bActionType);
                    break;

                case ViewModelCode.AGENTREMARKHISLST:
                    CreatePage(typeof(AgentRemarkHisDtlView).Module.Name, typeof(AgentRemarkHisDtlView).FullName, "AGENTREMARKHISDTL", pParam, pParam.bActionType);
                    break;
                case ViewModelCode.UCPHOTOENLARGE:
                    if (pActionType == "DELETE") {
                        DeleteAgentDoc(pParam.bData);
                    } else if (pActionType == "EXPORT")
                        DownLoadAgentDoc(pParam.bData);
                    break;

                case ViewModelCode.POPUPUPLOADFILE:
                    if (pActionType == "DELETE") {
                        DeleteAgentDoc(pParam.bData);
                    } else if (pActionType == "EXPORT") {
                        DownLoadAgentDoc(pParam.bData);
                    } else {
                        CreatePopup("RollsMary.Base.dll", "RollsMary.Base.View.Popup.PopupUploadFileView", ViewModelCode.POPUPUPLOADFILE, pParam, true, pParam.bActionType, true, false);
                    }
                    break;
            }
        }


        public async void Load_AgentSummary(GetAgentSummaryRt pGetAgentSummaryRt) {
            try {

                Load_AgentTypeRatio(pGetAgentSummaryRt.pAgentCodeIn);
                //Load_AgentSummary_FollowGrp(pGetAgentSummaryRt.pAgentCodeIn);
                LoadAgentFollow(pGetAgentSummaryRt.pAgentCodeIn);
                //this.IsBusy = true;
                //Get agent general info
                IsAgentInfoBusy = true;

                GetAgentSummaryRp _agentSummaryRp = await __repository.GetAgentSummary(pGetAgentSummaryRt);

                if (_agentSummaryRp.msg == "OK") {
                    GetAgentSummaryResult _rtn = _agentSummaryRp.wData;

                    this.AgentSummaryData = _rtn;

                    if (_rtn != null) {

                        //if (LoginInfo.wIsCounter) {
                        //    Func.SendMoniterMessage(new Share.Models.DualMonDataModel() {
                        //        wAgentCode = AgentSummaryData.wAgentCode,
                        //        wAgentCName = AgentSummaryData.wCName,
                        //        wType = "AGENT",
                        //        wAmount = null,
                        //        wTotalAmount = null,
                        //        wCurDateTime = DateTime.UtcNow.AddHours(8)
                        //    });

                        //    PostIPad3Bo(IPAD3BOType.Post_Profile, new Ipad3Bo_PostAgentProfileActionModel() {
                        //        pdevice = LoginInfo.wDevice,
                        //        ptoken = "",
                        //        wAccountType = AgentSummaryData.wAccountType,
                        //        wAgentCodeIn = AgentSummaryData.wAgentCodeIn,
                        //        wAgentCode = AgentSummaryData.wAgentCode,
                        //        wCName = AgentSummaryData.wCName,
                        //        pGender = AgentSummaryData.wSex.ToString(),
                        //        wLanguage = AgentSummaryData.wLang1,
                        //        pAgentType_AP = "A"

                        //    });
                        //}

                        UcAgentPhotoVM.wRefRID = AgentSummaryData.RowID;
                        UcAgentIDVM.wRefRID = AgentSummaryData.RowID;
                        UcAgentPassportVM.wRefRID = AgentSummaryData.RowID;
                        UcAgentApplicationVM.wRefRID = AgentSummaryData.RowID;
                        UcAgentSignatureVM.wRefRID = AgentSummaryData.RowID;
                        UcPhotoVM = UcAgentIDVM;

                        wAgentTypeV2 = AgentSummaryData.wAgentType;

                        GetAgentAuthByCodeInRp _agentAuthRp = await __repository.GetAgentAuthByCodeIn(new GetAgentAuthByCodeInRt() {
                            pAgentCodeIn = pGetAgentSummaryRt.pAgentCodeIn,
                            pType = ""
                        });
                        AgentAuthByCodeInDataList = new ObservableCollection<GetAgentSummary_AgentAuthResult>(_agentAuthRp.wLst.Where(q => q.wAuthIdentity != "ASSISTANT" && q.wAuthIdentity != "MARKETNG" && q.wAuthIdentity != "DIRECTOR").OrderByDescending(q => q.wAuthIdentity == "AUTH").ThenBy(q => q.wAuthIdentity));


                        //Update IVR User
                        List<GetAgentSummary_AgentAuthResult> _agentCodeInList = AgentAuthByCodeInDataList.ToList();
                        _agentCodeInList.Add(new GetAgentSummary_AgentAuthResult() {
                            wAgentCodeIn = AgentSummaryData.wAgentCodeIn,
                            wAgentCode_Display = AgentSummaryData.wAgentCode_Display,
                            wCName = AgentSummaryData.wCName
                        });

                        if (_agentCodeInList.Count() > 0) {
                            foreach (GetAgentSummary_AgentAuthResult _auth in _agentCodeInList) {
                                string _currAgentCodeIn = _auth.wAgentCodeIn;
                                string _currAgentCode_Display = _auth.wAgentCode_Display;
                                string _currAgentName = _auth.wCName;

                                if (SysInfo.CiscoOut != null && !string.IsNullOrEmpty(SysInfo.CiscoOut.Guid)) {
                                    //user selection has higher priority
                                    if (_agentCodeInList.Where(w => w.wAgentCodeIn == SysInfo.CiscoOut.AgentCodeIn).Any()) {
                                        _currAgentCodeIn = _agentCodeInList.Where(w => w.wAgentCodeIn == SysInfo.CiscoOut.AgentCodeIn).Select(s => s.wAgentCodeIn).FirstOrDefault() ?? "";
                                        _currAgentCode_Display = _agentCodeInList.Where(w => w.wAgentCodeIn == SysInfo.CiscoOut.AgentCodeIn).Select(s => s.wAgentCode_Display).FirstOrDefault() ?? "";
                                        _currAgentName = _agentCodeInList.Where(w => w.wAgentCodeIn == SysInfo.CiscoOut.AgentCodeIn).Select(s => s.wCName).FirstOrDefault() ?? "";
                                    }

                                    if (SysInfo.CiscoOut.TelAgentList.Where(w => w.AgentCodeIn == _currAgentCodeIn).Any()) {
                                        //if (SysInfo.CiscoOut.AgentCodeIn != _currAgentCodeIn) {
                                        SetActionUpdateTelRequestAgentRp _requestAgentRtn = await __repository.SetActionUpdateTelRequestAgent(new SetActionUpdateTelRequestAgentRt() {
                                            bMainCompNo = Share.Global.LoginInfo.wCompMainNo,
                                            pAgentCodeIn = _currAgentCodeIn,
                                            pGuid = SysInfo.CiscoOut.Guid
                                        });

                                        if (_requestAgentRtn.msg == "OK") {
                                            SysInfo.CiscoOut.AgentCodeIn = _currAgentCodeIn;
                                            SysInfo.CiscoOut.AgentCode = _currAgentCode_Display;
                                            SysInfo.CiscoOut.AgentName = _currAgentName;
                                        } else {
                                            ShowMessage(DialogType.Caution, Lang.global_msgError + ":" + _requestAgentRtn.msg);
                                            return;
                                        }
                                        //}

                                        break;
                                    }

                                } else if (SysInfo.CiscoIn != null && !string.IsNullOrEmpty(SysInfo.CiscoIn.Guid)) {
                                    //user selection has higher priority
                                    if (_agentCodeInList.Where(w => w.wAgentCodeIn == SysInfo.CiscoIn.AgentCodeIn).Any()) {
                                        _currAgentCodeIn = _agentCodeInList.Where(w => w.wAgentCodeIn == SysInfo.CiscoIn.AgentCodeIn).Select(s => s.wAgentCodeIn).FirstOrDefault() ?? "";
                                        _currAgentCode_Display = _agentCodeInList.Where(w => w.wAgentCodeIn == SysInfo.CiscoIn.AgentCodeIn).Select(s => s.wAgentCode_Display).FirstOrDefault() ?? "";
                                        _currAgentName = _agentCodeInList.Where(w => w.wAgentCodeIn == SysInfo.CiscoIn.AgentCodeIn).Select(s => s.wCName).FirstOrDefault() ?? "";
                                    }

                                    if (SysInfo.CiscoIn.TelAgentList.Where(w => w.AgentCodeIn == _currAgentCodeIn).Any()) {
                                        //if (SysInfo.CiscoIn.AgentCodeIn != _currAgentCodeIn) {
                                        SetActionUpdateTelRequestAgentRp _requestAgentRtn = await __repository.SetActionUpdateTelRequestAgent(new SetActionUpdateTelRequestAgentRt() {
                                            bMainCompNo = Share.Global.LoginInfo.wCompMainNo,
                                            pAgentCodeIn = _currAgentCodeIn,
                                            pGuid = SysInfo.CiscoIn.Guid
                                        });

                                        if (_requestAgentRtn.msg == "OK") {
                                            SysInfo.CiscoIn.AgentCodeIn = _currAgentCodeIn;
                                            SysInfo.CiscoIn.AgentCode = _currAgentCode_Display;
                                            SysInfo.CiscoIn.AgentName = _currAgentName;
                                        } else {
                                            ShowMessage(DialogType.Caution, Lang.global_msgError + ":" + _requestAgentRtn.msg);
                                            return;
                                        }
                                        //}

                                        break;
                                    }
                                }
                            }
                        }



                        bool __isSHR_InterfaceOn = false;


                        VisAgentAuth = Visibility.Visible;

                        if (AgentSummaryData.wType != "AGENT") {

                            VisAgentAuth = Visibility.Collapsed;
                        }

                        if (LoginInfo.wLineGrp != "") {
                            //用戶各廳概況舊版沒有，先不用處理
                        }

                        if (__isSHR_InterfaceOn == true) {
                            VisAgentAuth = Visibility.Collapsed;

                        }



                    }

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _agentSummaryRp.msg);
                }
            } finally {
                //this.IsBusy = false;
                IsAgentInfoBusy = false;
            }
        }




        #endregion public functions

        #region private functions


        private void Check_Detail(string DetailTitle) {


            switch (DetailTitle) {

                case "SHOWAGENTDATA":
                    IsShowAgentData = true;
                    //if (IsShowAgentData) {
                    //    Load_AgentSummary(GetAgentSummaryRt);
                    //}

                    break;

                case "SHOWAGENTREMARKHIS":
                    IsShowAgentRemarkHisDtl = true;
                    //if (IsShowAgentRemarkHisDtl) {
                    Load_AgentRemark();
                    //}

                    break;

                case "SHOWAGENTMEMBERCARD":
                    IsShowAgentMemberCard = true;
                    //if (IsShowAgentMemberCard) {
                    Load_AgentCard();
                    //}
                    break;

                case "SHOWAGENTRELATE":
                    IsShowAgentRelateCustomer = true;
                    //if (IsShowAgentRelateCustomer) {
                    Load_CustLst();
                    //}
                    break;

                case "SHOWAGENTLEVEL":
                    IsShowAgentLevel = true;
                    Load_AgentLevel();

                    break;
                case "SHOWAGENTDOC":
                    IsShowAgentDoc = true;
                    //if (IsShowAgentDoc) {
                    Load_AgentDoc();
                    //}
                    break;

            }

            ResetShowDetail(DetailTitle);
        }

        private void ResetShowDetail(string DetailTitle) {
            IsShowAgentData = DetailTitle == "SHOWAGENTDATA" ? IsShowAgentData : false;
            IsShowAgentRemarkHisDtl = DetailTitle == "SHOWAGENTREMARKHIS" ? IsShowAgentRemarkHisDtl : false;
            IsShowAgentMemberCard = DetailTitle == "SHOWAGENTMEMBERCARD" ? IsShowAgentMemberCard : false;
            IsShowAgentRelateCustomer = DetailTitle == "SHOWAGENTRELATE" ? IsShowAgentRelateCustomer : false;
            IsShowAgentLevel = DetailTitle == "SHOWAGENTLEVEL" ? IsShowAgentLevel : false;
            IsShowAgentDoc = DetailTitle == "SHOWAGENTDOC" ? IsShowAgentDoc : false;
        }

        private void EditCustomer(object data) {
            try {
                CreatePopup("RollsMary.Agent.dll", "RollsMary.Agent.View.CustomerDtlView", "", new EditCustomerMessage { RowId = SelectedCustItemData.RowID, bActionType = ActionType.EDIT, bFunctionCd = ViewModelCode.CUSTOMERDTL, bAgentCodeIn = AgentSummaryData.wAgentCodeIn }, true, ActionType.EDIT, true, true);
                Load_CustLst();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }

        }



        //會員卡翻頁
        private void _AgentCard_UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    Load_AgentCard();
                    break;
            }
        }

        private async void Load_AgentSummary_FollowGrp(string pAgentCodeIn) {
            GetAgentFollowGroupDetailRp _rtn2 = await __repository.GetAgentFollowGroupDetail(pAgentCodeIn);
            if (_rtn2.msg == "OK" && _rtn2.wLst != null && _rtn2.wLst.Count() > 0) {
                MainResponseStaffLst = _rtn2.wLst.Where(x => x.wKey == "MAIN").ToList();
                BdGroupLst = _rtn2.wLst.Where(x => x.wKey == "BDGROUP").ToList();
                MarketResponseStaffLst = _rtn2.wLst.Where(x => x.wKey == "MARKET").ToList();
                OverseaResponseStaffLst = _rtn2.wLst.Where(x => x.wKey == "OVERSEA").ToList();
            }
        }

        private async void LoadAgentFollow(string pAgentCodeIn) {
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

            var _Task_Follow = __repository.GetAgentFollowAsync(_rt);
            var _Task_Follow_Dtl = __repository.GetAgentFollowDtl_ByAgentCodeIn(_rt2);

            await Task.WhenAll(_Task_Follow, _Task_Follow_Dtl);


            GetAgentFollowRp _FollowRtn = await _Task_Follow;
            GetAgentFollowDtl_ByAgentCodeInRp _FollowDtlRtn = await _Task_Follow_Dtl;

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
                            UcAgentFollowViewModel _vm = new UcAgentFollowViewModel(__repository);
                            _vm.wTeamName = _isStart ? item.wTeamName : "|  " + item.wTeamName;

                            _vm.TeamStaffLst = AgentFollowDtlList.Where(x => x.wAgentFollowRid.Equals(item.RowID)).ToList();

                            _rtnlist.Add(new ViewModel.AgentFollowListItem {

                                UcAgentFollowVM = _vm
                            });

                            _isStart = false;
                        }
                    }
                }

                this.AgentFollowVMList = _rtnlist;
            }

        }


        private async void Load_AgentCard() {

            try {
                IsMemberCardBusy = true;
                GetAgentCardInfoListRp _agentCardInfoListRp = await __repository.GetAgentCardInfoList(new GetAgentCardInfoListRt() {
                    pAgentCodeIn = AgentSummaryData.wAgentCodeIn,
                    pCardCodeIn = "",
                    //pYear = UcTopDateVM.wYear,//__ucDateVM.wYear,
                    //pMonth = UcTopDateVM.wMonth,//__ucDateVM.wMonth
                    pYear = UcMCardDateVM.wYear,
                    pMonth = UcMCardDateVM.wMonth,
                    bSort = _AgentCard_UcPagerVM.SortParam,
                    bPageNum = _AgentCard_UcPagerVM.PageNum,
                    bPageSize = _AgentCard_UcPagerVM.PageSize
                });

                //AgentCardInfoDataList = new ObservableCollection<GetAgentCardInfoResult>(_agentCardInfoListRp.wLst.Where(p => p.wStatus == 'A'));
                AgentCardInfoDataList = new ObservableCollection<GetAgentCardInfoResult>(_agentCardInfoListRp.wLst);//wStatus == 'A'已經放到sp裡面
                _AgentCard_UcPagerVM.RecordCount = AgentCardInfoDataList.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
            } finally {
                IsMemberCardBusy = false;
            }
        }
        private async void Load_CustLst() {
            try {
                IsCustomerBusy = true;
                GetCustomerUC_AgentRt _custUCRt = new GetCustomerUC_AgentRt() { pAgentCodeIn = AgentSummaryData.wAgentCodeIn, pGroup = string.Empty, pRollTranNo = string.Empty };
                GetCustomerUC_AgentRp _custUCRp = await __repository.GetCustomerUC(_custUCRt);
                if (_custUCRp.msg == "OK") {
                    CustomerDataList_All = new ObservableCollection<GetCustomer_UserControlResult>(_custUCRp.wCustomerLst);
                    CustomerDataList = new ObservableCollection<GetCustomer_UserControlResult>(_custUCRp.wCustomerLst.Take(200));
                } else {
                    CustomerDataList_All = new ObservableCollection<GetCustomer_UserControlResult>();
                    CustomerDataList = new ObservableCollection<GetCustomer_UserControlResult>();
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _custUCRp.msg);
                }
            } finally {
                IsCustomerBusy = false;
            }
        }

        private void Load_AgentLevel() {
            List<AgentLevel> Lst = new List<AgentLevel>();

            string Path = "/RollsMary.Share;Component/Resources/images/";


            for (int i = 1; i < 8; i++) {
                Visibility VisUpgradeText = Visibility.Collapsed;
                string UpgradeRequireTxt = "";
                string CardImage = "";
                decimal CardImageHeight = 120;
                decimal CardImageWidth = 140;
                string ArrowImage = "gosilver02";
                string LevelTitle = "";

                if (i != 1) {
                    if ((i - 1).ToString() == AgentSummaryData.wAccountType) {
                        VisUpgradeText = Visibility.Visible;
                        UpgradeRequireTxt = "10 " + Lang.tenk;
                    }
                }

                CardImage = Path + "Card_" + i.ToString() + "-gradient";

                if (AgentSummaryData.wAccountType == i.ToString()) {

                    CardImage = CardImage + "_s";
                    CardImageHeight = 200;
                    CardImageWidth = 220;
                    ArrowImage = "gogold02";
                }

                LevelTitle = getLevelTitle(i);

                Lst.Add(new AgentLevel() {
                    ArrowImage = i != 7 ? Path + ArrowImage + ".png" : string.Empty,
                    CardImage = CardImage + ".png",
                    CardImageHeight = CardImageHeight,
                    CardImageWidth = CardImageWidth,
                    GridWidth = CardImageWidth + 50,
                    LevelTitle = LevelTitle,
                    UpgradeRequireTxt = UpgradeRequireTxt,
                    VisUpgradeText = VisUpgradeText
                });
            }

            AgentLevelList = Lst;

        }

        private string getLevelTitle(int pAgentType) {
            string title = "";
            switch (pAgentType) {
                case 1:
                    title = Lang.global_txtAgentAccountType1Desc + " (" + Lang.txtNewMember + ")";
                    break;
                case 2:
                    title = Lang.global_txtAgentAccountType2 + " > 0" + Lang.tenk;
                    break;
                case 3:
                    title = Lang.global_txtAgentAccountType3 + " ≥ 1" + Lang.txtHundredm + " < 3" + Lang.txtHundredm;
                    break;
                case 4:
                    title = Lang.global_txtAgentAccountType4 + " ≥ 3" + Lang.txtHundredm + " < 6" + Lang.txtHundredm;
                    break;
                case 5:
                    title = Lang.global_txtAgentAccountType5 + " ≥ 6" + Lang.txtHundredm + " < 10" + Lang.txtHundredm;
                    break;
                case 6:
                    title = Lang.global_txtAgentAccountType6 + " ≥ 10" + Lang.txtHundredm + " < 15" + Lang.txtHundredm;
                    break;
                case 7:
                    title = Lang.global_txtAgentAccountType7 + " ≥ 15" + Lang.txtHundredm;
                    break;
            }
            return title;
        }

        private async void Load_AgentRemark() {
            try {
                IsAgentRemarkBusy = true;
                this.GetAgentByAgentCodeRt.pAgentCodeIn = AgentSummaryData.wAgentCodeIn;
                this.GetAgentByAgentCodeRt.pAgentCode = AgentSummaryData.wAgentCode;
                // Fix Bug:Task #21424 查數易沒有顯示不活躍戶口的備註 (OP#3399)，去掉GetAgentByAgentCode，
                // 不活躍的這個去掉GetAgentByAgentCode sp Get不出來，也可以不用Get
                // GetAgentByAgentCodeRp _agentRp = await __repository.GetAgentByAgentCode(GetAgentByAgentCodeRt);
                // If(_agentRp != null && _agentRp.wData != null) {
                GetAgentRemarkHistoryRp _agentRemarkHistoryRp = await __repository.GetAgentRemarkHistoryListAsync(new GetAgentRemarkHistoryRt() {
                    pAgentCodeIn = AgentSummaryData.wAgentCodeIn,//_agentRp.wData.wAgentCodeIn,
                    pCompNo = Share.Global.LoginInfo.wCompNo,
                    pUserRid = Share.Global.LoginInfo.wUserRid ?? 0,
                    pForFunc = string.Join(",", RemarkForFuncOptLst.Where(q => q.IsSelected == true).Select(s => s.Key.ToString()).ToArray()),
                    pLocation = string.Join(",", RemarkForLocationOptLst.Where(q => q.IsSelected == true).Select(s => s.Key.ToString()).ToArray())
                });
                AgentRemarkHisForAgentSummayDataList = (_agentRemarkHistoryRp.mLst != null && _agentRemarkHistoryRp.mLst.Count() > 0) ? new ObservableCollection<GetAgentRemarkHisForAgentSummayResult>(_agentRemarkHistoryRp.mLst.OrderByDescending(o => o.wImportance)) : null;
                // }
            } finally {
                IsAgentRemarkBusy = false;
            }
        }

        private void OnRemarkHisSelectedChangedData() {
            Load_AgentRemark();
        }

        private void OnRemarkHisListCommand() {
            CreatePage(typeof(AgentRemarkHisLstView).Module.Name, typeof(AgentRemarkHisLstView).FullName, "AGENTREMARKHISLST", new ModelBase() { bAgentCodeIn = AgentSummaryData.wAgentCodeIn }, ActionType.SEARCH);
        }

        private void EditRemarkHisData(object pRecord) {
            Check_ActionCodeProcess("EDIT", new EditAgentRemarkHisMessage() {
                RowId = ((GetAgentRemarkHisForAgentSummayResult)pRecord).RowID,
                pActionType = 'U',
                bActionType = ActionType.EDIT
            }, ViewModelCode.AGENTREMARKHISLST);
        }

        private void OnAddNewAgentRemarkHisCommand() {
            try {
                if ((!string.IsNullOrEmpty(AgentSummaryData.wAgentCodeIn)) || AgentSummaryData.wAgentCodeIn != ".") {
                    Check_ActionCodeProcess("INSERT", new EditAgentRemarkHisMessage() { RowId = -1, pActionType = 'I', bActionType = ActionType.INSERT, AgentCodeIn = AgentSummaryData.wAgentCodeIn }, ViewModelCode.AGENTREMARKHISLST);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        private void OnAddNewAgentDocCommand() {
            try {
                if ((!string.IsNullOrEmpty(AgentSummaryData.wAgentCodeIn)) || AgentSummaryData.wAgentCodeIn != ".") {
                    Check_ActionCodeProcess("UPDATE", new UploadFileModel() {
                        wRefRID = AgentSummaryData.RowID.ToString(),
                        wCategory = FileCategory.AGENT.ToString(),
                        wRefTable = "mAgent",
                        pShowType = FileType.ID | FileType.APPLICATION | FileType.PASSPORT | FileType.PHOTO | FileType.SIGNATURE | FileType.OTHER,
                        wType = FilterDocFileType,
                        bActionType = ActionType.INSERT
                    }, ViewModelCode.POPUPUPLOADFILE);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        private void OnDeleteAgentDocCommand(GetDocumentByRefRidResult doc) {
            if (doc.wType != "OTHER")
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = doc }, ViewModelCode.UCPHOTOENLARGE);
            else

                Check_ActionCodeProcess("DELETE", new UploadFileModel() {
                    RowID = doc.RowID,
                    wRefRID = AgentSummaryData.wAgentCodeIn,
                    wCategory = FileCategory.AGENT.ToString(),
                    wRefTable = "mAgent",
                    bActionType = ActionType.DELETE,
                    bData = doc
                }, ViewModelCode.POPUPUPLOADFILE);
        }

        private async void DeleteAgentDoc(object bData) {
            var obj = bData as GetDocumentByRefRidResult;
            var rp = await __repository.SetDocumentAsync(new SetDocument_AgentRt() {
                pDocumentModel = new GetDocumentResult[] { new GetDocumentResult() { RowID = obj.RowID, wStatus = obj.wStatus } },
                bActionType = 'D',
                bMainCompNo = LoginInfo.wCompMainNo
            });
            if (rp.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                IsAgentDocChangePhoto = true;
                IsAgentDocChangePassport = true;
                IsAgentDocChangeID = true;
                IsAgentDocChangeApplicaion = true;
                IsAgentDocChangeSignature = true;
                Load_AgentDoc();
                UcAgentPhotoVM.wRefRID = this.AgentSummaryData.RowID;
                UcAgentIDVM.wRefRID = this.AgentSummaryData.RowID;
                UcAgentPassportVM.wRefRID = this.AgentSummaryData.RowID;
                UcAgentApplicationVM.wRefRID = this.AgentSummaryData.RowID;
                UcAgentSignatureVM.wRefRID = this.AgentSummaryData.RowID;
            } else {
                ShowMessage(DialogType.Error, rp.msg);
            }
        }

        private void DownLoadAgentDoc(object bData) {
            var obj = bData as GetDocumentByRefRidResult;
            if (obj != null && obj.wFileData != null && obj.wFileData.Bytes.Length > 0) {
                var dialog = new SaveFileDialog {
                    FileName = obj.wDocName,
                    DefaultExt = "." + obj.wDocExt,
                    Filter = string.Format("{0}|*.{0}|{1} (*.*)|*.*", obj.wDocExt, Lang.txtAllFiles),
                    FilterIndex = 1
                };
                if (dialog.ShowDialog() ?? false) {
                    try {
                        MemoryStream _ms = new MemoryStream();
                        var _imgExtLst = new List<string> { "jpg", "jpeg", "gif", "png" };

                        if (_imgExtLst.Contains(obj.wDocExt.ToLower())) {
                            BitmapSource bitmap = (BitmapSource)new ImageSourceConverter().ConvertFrom(obj.wFileData.Bytes);

                            _ms = new MemoryStream();
                            JpegBitmapEncoder encoder = new JpegBitmapEncoder();
                            encoder.Frames.Add(BitmapFrame.Create(Utils.AddWatermark(bitmap, LoginInfo.wUserId, null)));
                            encoder.Save(_ms);
                        } else {
                            _ms = new MemoryStream(obj.wFileData.Bytes);

                        }

                        using (var stream = dialog.OpenFile()) {
                            var writer = new BinaryWriter(stream);
                            writer.Write(_ms.ToArray());
                        }
                    } catch (Exception ex) {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + ex.Message);
                    }
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                }
            }
        }

        private void ChangNotInFileTypeLstToOther(List<GetDocumentByRefRidResult> pList) {
            foreach (GetDocumentByRefRidResult item in pList) {
                int _count = FileTypeLst.Options.Where(s => s.Key == item.wType).Count();
                if (_count == 0) {
                    item.wType = FileType.OTHER.ToString();
                }
            }
        }

        private async void Load_AgentDoc() {
            try {
                IsAgentDocBusy = true;
                GetDocumentByRefRidRp _docRp = await __repository.GetDocumentByRefRid(new GetDocumentByRefRidRt() {
                    pRefRID = AgentSummaryData.RowID,
                    pCategory = FileCategory.AGENT.ToString()
                });
                if (_docRp.msg == "OK") {
                    AgentDocList = new ObservableCollection<GetDocumentByRefRidResult>();
                    List<GetDocumentByRefRidResult> _lst = new List<GetDocumentByRefRidResult>(_docRp.wLst);
                    //轉類型
                    ChangNotInFileTypeLstToOther(_lst);
                    AgentDocList = new ObservableCollection<GetDocumentByRefRidResult>(_lst);
                } else {
                    AgentDocList = new ObservableCollection<GetDocumentByRefRidResult>();
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _docRp.msg);
                }
            } finally {
                IsAgentDocBusy = false;
            }
        }

        private void OnDownLoadAgentDocCommand(GetDocumentByRefRidResult param) {
            //DownLoadAgentDoc(param);
            if (param.wType != "OTHER")
                Check_ActionCodeProcess("EXPORT", new ModelBase() { bData = param }, ViewModelCode.UCPHOTOENLARGE);
            else
                Check_ActionCodeProcess("EXPORT", new ModelBase() { bData = param }, ViewModelCode.POPUPUPLOADFILE);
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

        private async void Load_AgentTypeRatio(string wAgentCodeIn) {
            __agentTypeRatioRp = await __repository.GetAgentTypeRatioAsync(new GetAgentTypeRatioRt() {
                pAgentCodeIn = wAgentCodeIn//,
                //pEndYear = LoginInfo.wYearMth.Substring(0, 4),
                //pEndMonth = LoginInfo.wYearMth.Substring(4, 2),
                //pNumOfMonth = 3
            });
            if (__agentTypeRatioRp.wLst != null) {
                AgentTypeRatioList = new ObservableCollection<GetAgentTypeRatioResult>(__agentTypeRatioRp.wLst);
                int wAgentCount, wGamblersCount;
                wAgentCount = wGamblersCount = 0;
                decimal wAgentCapital, wGamblersCapital;
                wAgentCapital = wGamblersCapital = decimal.Zero;
                if (AgentTypeRatioList.Any()) {
                    wAgentCount = AgentTypeRatioList.Sum(s => s.wAgentCount) ?? 0;
                    wAgentCapital = AgentTypeRatioList.Sum(s => s.wAgentCapital) ?? 0;
                    wGamblersCount = AgentTypeRatioList.Sum(s => s.wGamblersCount) ?? 0;
                    wGamblersCapital = AgentTypeRatioList.Sum(s => s.wGamblersCapital) ?? 0;
                }

                if (wAgentCount + wGamblersCount > 0) {
                    wAgentCountRatio = (int)(((decimal)wAgentCount / (decimal)(wAgentCount + wGamblersCount)) * 100);
                    wGamblersCountRatio = (100 - wAgentCountRatio);
                }
                if (wAgentCapital + wGamblersCapital > 0) {
                    wAgentCapitalRatio = (int)((wAgentCapital / (wAgentCapital + wGamblersCapital)) * 100);
                    wGamblersCapitalRatio = (100 - wAgentCapitalRatio);
                }
            }
        }

        private void OnDialCommand(object pRecord) {
            GetAgentSummary_AgentAuthResult AgentAuthResult = (GetAgentSummary_AgentAuthResult)pRecord;
            bool rtnResult = false;
            if (AgentAuthResult.wAuthIdentity == "MDBOSS") {
                ShowMessage(DialogType.Error, Lang.msgErrFail + "\r\n" + Lang.txtMDBoss);
            } else {
                rtnResult = CreatePopup(typeof(RollsMary.Base.View.Popup.PopupIVRView), "ChnageIVRPWD", new RollsMary.Base.Model.ActionByModel() {
                    IVRType = IVRType.CALL_AGENT,
                    pAgentCodeIn = AgentAuthResult.wAgentCodeIn,
                    pUpLvlAgentCodeIn = AgentAuthResult.wUpLvlAgentCodeIn,
                    pType = AgentAuthResult.wType
                });
                if (rtnResult)
                    base.Run_CloseCommand(PopupResultType.Success);
            }
        }

        private void EditAuthData(object pRecord) {
            var obj = (GetAgentSummary_AgentAuthResult)pRecord;
            string _helpKey = "EditAgent";
            if (obj.wType == "STORE") {
                _helpKey = "EditStore";
            }
            Check_ActionCodeProcess("EDIT", new EditAgentMessage() {
                RowId = obj.RowID,
                pActionType = 'U',
                bActionType = ActionType.EDIT,
                Key = _helpKey,
                UpLvlAgentCodeIn = obj.wUpLvlAgentCodeIn
            }, ViewModelCode.AGENTLST);
        }

        public async void Load_AgentIdentity() {
            ShowCelebrity = false;
            ShowSpecialAcct = false;

            try {
                GetAgentIdentityLstRp _u = await __repository.GetAgentIdentityLst(new GetAgentIdentityLstRt() { pAgentCodeIn = AgentSummaryData.wAgentCodeIn, pDeptRid = LoginInfo.wDeptRid ?? 0 });

                if (_u.msg == "OK") {
                    AgentIdentityLstData = new List<GetAgentIdentityLstResult>(_u.wLst);

                    ShowCelebrity = AgentIdentityLstData.Where(m => m.wType == "CELEBRITY").Any();
                    ShowSpecialAcct = AgentIdentityLstData.Where(m => m.wType == "SPECIAL_ACCT").Any();
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }

        }

        private void Load_Files() {
            IsAgentDocChangePhoto = true;
            IsAgentDocChangePassport = true;
            IsAgentDocChangeID = true;
            IsAgentDocChangeApplicaion = true;
            IsAgentDocChangeSignature = true;
            Load_AgentDoc();
            UcAgentPhotoVM.wRefRID = this.AgentSummaryData.RowID;
            UcAgentIDVM.wRefRID = this.AgentSummaryData.RowID;
            UcAgentPassportVM.wRefRID = this.AgentSummaryData.RowID;
            UcAgentApplicationVM.wRefRID = this.AgentSummaryData.RowID;
            UcAgentSignatureVM.wRefRID = this.AgentSummaryData.RowID;
        }

        public override void Pop_Page(object pValue) {
            base.Pop_Page(pValue);

            switch (UcPopUpControlObject.pPage) {
                case "PopGetExpTranByAgentCage_Int":
                    //PopUp_page(new UcPopUpControlObject() {
                    //    pPage = UcPopUpControlObject.pPage,
                    //    pValue = UcPopUpControlObject.pValue,
                    //    pRecord = UcPopUpControlObject.pRecord,
                    //    pObject = UcMCardDateVM.wYearMth
                    //});
                    this.UcPopUpControlObject.pObject = UcMCardDateVM.wYearMth;
                    PopUp_page(UcPopUpControlObject);
                    break;
                case "PopGetExpTranByAgentCage_Ext":
                    //PopUp_page(new UcPopUpControlObject() {
                    //    pPage = UcPopUpControlObject.pPage,
                    //    pValue = UcPopUpControlObject.pValue,
                    //    pRecord = UcPopUpControlObject.pRecord,
                    //    pObject = UcMCardDateVM.wYearMth
                    //});

                    this.UcPopUpControlObject.pObject = UcMCardDateVM.wYearMth;
                    PopUp_page(UcPopUpControlObject);

                    break;
                case "PopGetAgentSummary_CustRatioDtl":
                    //PopUp_page(new UcPopUpControlObject() {
                    //    pPage = UcPopUpControlObject.pPage,
                    //    pValue = UcPopUpControlObject.pValue,
                    //    pRecord = UcPopUpControlObject.pRecord,
                    //    pObject = __agentTypeRatioRp
                    //});
                    //UcPopUpControlObject.pObject = __agentTypeRatioRp;
                    this.UcPopUpControlObject.pObject = __agentTypeRatioRp;
                    PopUp_page(UcPopUpControlObject);
                    break;
                default:
                    break;
            }

            //PopUp_page(UcPopUpControlObject);
        }


        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);

            if (pFunctionCd == ViewModelCode.AGENTDTL.ToString() && pRtnType == PopupResultType.Success) {
                //LoadCRMashboard();
            }
            //else if (pFunctionCd == ViewModelCode.AGENTDTL.ToString() && pRtnType == PopupResultType.Cancel) {
            //    Load_Files();
            //} else if (pFunctionCd == ViewModelCode.POPUPUPLOADFILE.ToString() && pRtnType == PopupResultType.Success) {
            //    Load_Files();
            //} else if (pFunctionCd == ViewModelCode.SETTLEINSTANT && pRtnType == PopupResultType.Success && IsShowPointsStatusDtl) {
            //    LoadPointsStatus();
            //} 
            else if (pFunctionCd == ViewModelCode.AGENTEXT && pRtnType == PopupResultType.Success) {
                //LoadCRMashboard();
            }
        }
        #endregion

    }

    public class AgentLevel {
        public Visibility VisUpgradeText { get; set; }
        public string UpgradeRequireTxt { get; set; }
        public string CardImage { get; set; }
        public decimal CardImageHeight { get; set; }
        public decimal CardImageWidth { get; set; }
        public decimal GridWidth { get; set; }
        public string ArrowImage { get; set; }
        public string LevelTitle { get; set; }

    }
}
