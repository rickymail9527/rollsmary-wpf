using GalaSoft.MvvmLight.Command;
using Microsoft.Win32;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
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

namespace RollsMary.Agent.ViewModel {
    /// <summary>
    /// RollsMary > 戶口 > 巨額報表管理
    /// </summary>
    public class RoveDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            if (UcAgentCodeVM != null) {
                UcAgentCodeVM.PropertyChanged -= __UcAgentCodeVM_PropertyChanged;
                UcAgentCodeVM.Cleanup();
            }

            if (UcCustomerVM != null) {
                UcCustomerVM.PropertyChanged -= __ucCustomerVM_PropertyChanged;
                UcCustomerVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RoveDtlViewModel>(TypeKey);
        }

        #region private properties
        private IAgentRepository _repository;
        private ObservableCollection<GetDocumentByRefRidResult> __agentDocList = new ObservableCollection<GetDocumentByRefRidResult>();
        private ObservableCollection<GetDocumentByRefRidResult> __playerDocList = new ObservableCollection<GetDocumentByRefRidResult>();

        #endregion private properties
        private bool _isSavePrint = false;

        public RoveDtlViewModel(IAgentRepository pRepository) {
            _repository = pRepository;

            AddNewAgentDocCommand = new RelayCommand(OnAddNewAgentDocCommand);
            AddNewPlayerDocCommand = new RelayCommand(OnAddNewPlayerDocCommand);

            DeleteAgentDocCommand = new RelayCommand<GetDocumentByRefRidResult>(OnDeleteAgentDocCommand);
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROVEDTL;
            ModuleTitle = "ROVEDTL";
            TitleName = Lang.typeROVEDTL_Core;
            base.Set_ViewModel();
        }

        public RelayCommand AddNewAgentDocCommand { get; private set; }
        public RelayCommand AddNewPlayerDocCommand { get; private set; }
        public RelayCommand<GetDocumentByRefRidResult> DeleteAgentDocCommand { get; private set; }

        private bool _IsEdit = false;
        public bool IsEdit {
            get {
                return _IsEdit;
            }
            set {
                Set(() => IsEdit, ref _IsEdit, value);
                //__ucCustomerVM.wIsEnabled = IsEdit ? false : true;
            }
        }
        private bool _IsRecordEditable = true;
        public bool IsRecordEditable {
            get { return _IsRecordEditable; }
            set { Set(() => IsRecordEditable, ref _IsRecordEditable, value); }
        }

        private bool _IsAgentEditable = true;
        public bool IsAgentEditable {
            get { return _IsAgentEditable; }
            set { Set(() => IsAgentEditable, ref _IsAgentEditable, value); }
        }

        private bool _IsPlayerEditable = true;
        public bool IsPlayerEditable {
            get { return _IsPlayerEditable; }
            set { Set(() => IsPlayerEditable, ref _IsPlayerEditable, value); }
        }

        private UcCompanyViewModel __UcCompanyVM;

        public UcCompanyViewModel UcCompanyVM {
            get {
                if (__UcCompanyVM == null) {
                    __UcCompanyVM = new UcCompanyViewModel();
                    __UcCompanyVM.IsShowCurrCode = false;
                    __UcCompanyVM.IsShowLocation = false;
                    __UcCompanyVM.IsShowAllCompany = false;
                    __UcCompanyVM.VisCompText = Visibility.Collapsed;
                    //__UcCompanyVM.IsShowCage = false;
                    //__UcCompanyVM.IsShowComp = true;                    
                    //__UcCompanyVM.wCageCodeIn = LoginInfo.wCageCodeIn;
                    //__UcCompanyVM.wCompNo = LoginInfo.wCompNo;
                }
                return __UcCompanyVM;
            }
        }

        private bool _wStatus;
        public bool wStatus {
            get { return this._wStatus; }
            set {
                Set(() => wStatus, ref _wStatus, value);
                Rove.wStatus = (value) ? 'O' : 'C';
            }
        }

        //private bool _wIsSamePerson;
        //public bool wIsSamePerson {
        //    get { return this._wIsSamePerson; }
        //    set {
        //        Set(() => wIsSamePerson, ref _wIsSamePerson, value);
        //        if (value) {
        //            if (Rove.wHasThirdParty != 'Y') {
        //                Rove.wIsSamePerson = 'Y';
        //                Rove.wCustCName = Rove.wAgentCName;
        //                Rove.wCustEName = Rove.wAgentEName;
        //                Rove.wCustLastName = Rove.wAgentLastName;
        //                Rove.wCustFirstName = Rove.wAgentFirstName;
        //            }
        //        } else {
        //            if (Rove.wIsSamePerson != 'N') {
        //                Rove.wCustCName = string.Empty;
        //                Rove.wCustEName = string.Empty;
        //                Rove.wCustLastName = string.Empty;
        //                Rove.wCustFirstName = string.Empty;
        //                Rove.wIsSamePerson = 'N';
        //            }
        //        }
        //    }
        //}

        private bool _wIsBlacklist;
        public bool wIsBlacklist {
            get { return this._wIsBlacklist; }
            set {
                Set(() => wIsBlacklist, ref _wIsBlacklist, value);
                Rove.wIsBlacklist = (value) ? 'Y' : 'N';
            }
        }

        private SelectionList<Option> _wSourceOfFunds;
        public SelectionList<Option> wSourceOfFunds {
            get { return _wSourceOfFunds; }
            set {
                Set(() => wSourceOfFunds, ref _wSourceOfFunds, value);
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
                        using (var _ms = new MemoryStream(value.wFileData.ToArray())) {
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

        public string __DocImageErrorMsg;

        public string DocImageErrorMsg {
            get { return __DocImageErrorMsg; }
            private set {
                Set(() => DocImageErrorMsg, ref __DocImageErrorMsg, value);
            }
        }


        public ImageBrush __SelectedDocImage;

        public ImageBrush SelectedDocImage {
            get { return __SelectedDocImage; }
            private set {
                Set(() => SelectedDocImage, ref __SelectedDocImage, value);
            }
        }


        private string __AgentFilterDocFileType;

        public string AgentFilterDocFileType {
            get { return __AgentFilterDocFileType; }
            set {
                Set(() => AgentFilterDocFileType, ref __AgentFilterDocFileType, value);
                RaisePropertyChanged("AgentDocList");
            }
        }

        private string __PlayerFilterDocFileType;

        public string PlayerFilterDocFileType {
            get { return __PlayerFilterDocFileType; }
            set {
                Set(() => PlayerFilterDocFileType, ref __PlayerFilterDocFileType, value);
                RaisePropertyChanged("PlayerDocList");
            }
        }

        public ObservableCollection<GetDocumentByRefRidResult> AgentDocList {
            get {
                ObservableCollection<GetDocumentByRefRidResult> _lst;
                _lst = new ObservableCollection<GetDocumentByRefRidResult>(__agentDocList.Where(e => ((String.IsNullOrEmpty(AgentFilterDocFileType)) || e.wType == AgentFilterDocFileType))); //.Where(x=>x.wType.Equals("ROVE"))
                return _lst;
            }
            private set {
                Set(() => AgentDocList, ref __agentDocList, value);
            }
        }

        public ObservableCollection<GetDocumentByRefRidResult> PlayerDocList {
            get {
                ObservableCollection<GetDocumentByRefRidResult> _lst;
                _lst = new ObservableCollection<GetDocumentByRefRidResult>(__playerDocList.Where(e => ((String.IsNullOrEmpty(PlayerFilterDocFileType)) || e.wType == PlayerFilterDocFileType))); //.Where(x=>x.wType.Equals("ROVE"))
                return _lst;
            }
            private set {
                Set(() => PlayerDocList, ref __playerDocList, value);
            }
        }

        //將類型不是在列表的轉為其他(OTHER)
        private void ChangNotInFileTypeLstToOther(List<GetDocumentByRefRidResult> pList) {
            try {
                foreach (GetDocumentByRefRidResult item in pList) {
                    int _count = FileTypeLst.Options.Where(s => s.Key == item.wType).Count();
                    if (_count == 0) {
                        item.wType = FileType.OTHER.ToString();
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }
        }

        public override void Preload() {
            try {
                wSourceOfFunds = new SelectionList<Option>(SourceOfFundOptionLst.Options);
                if (ParamIn != null) {
                    switch (ParamIn.bActionType) {
                        case ActionType.UPDATE:
                            Rove = ParamIn.bData as GetRoveListResult;

                            LoadRoveDtlList();
                            LoadRoveIdentity();

                            UcAgentCodeVM.wAgentCodeIn = Rove.wAgentCodeIn;

                            wIsBlacklist = Rove.wIsBlacklist.Equals('Y');
                            wStatus = Rove.wStatus.Equals('O');
                            IsRecordEditable = Rove.wStatus.Equals('O');

                            if (!string.IsNullOrEmpty(Rove.wSourceOfFund))
                                foreach (string s in Rove.wSourceOfFund.Split('|'))
                                    wSourceOfFunds.Where(x => x.Item.Key.Equals(s)).FirstOrDefault().IsSelected = true;
                            IsEdit = true;

                            UcCompanyVM.wCompNo = Rove.wCompNo;

                            break;
                        case ActionType.INSERT:
                            Rove = new GetRoveListResult {
                                wDate = DateTime.Today,
                                wReviewDate = DateTime.Today,
                                wIsVoid = 'N',
                                wStatus = 'O',
                                wIsBlacklist = 'N',
                                RowID = 0,
                                wTranNo = "0",
                                wAuthBy = UpdateAuthRid,
                                wUpdBy = LoginInfo.wUserRid ?? 0,
                                wSourceOfFund = string.Empty,
                                wOtherSourceOfFund = string.Empty,
                                wStaffNo = "",
                                wCompNo = UcCompanyVM.wCompNo,
                                wRemark = string.Empty,
                                wReviewedByStaffNo = string.Empty,
                                wReviewedByStaffTitle = string.Empty,
                                wReportNo = string.Empty,
                                wHasThirdParty = 'Y'
                            };
                            wStatus = true;
                            wIsBlacklist = false;
                            RoveDtlDataList = new DataList<GetRoveDtlListResult>();
                            IsEdit = false;

                            UcCompanyVM.wCompNo = LoginInfo.wCompNo;
                            Insert_Data();
                            break;
                    }
                    SetButtonEnable(IsEdit);
                    UcAgentCodeVM.wIsEnabled = !IsEdit;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }

            base.Preload();
        }

        private void SetButtonEnable(bool IsEnabled) {
            Set_CommandEnable(CommandLst.DelCommand, IsEnabled);
            Set_CommandEnable(CommandLst.PrintCommand, IsEnabled);
            Set_CommandEnable(CommandLst.SavePrintCommand, true, false);

            if (Rove.wStatus == 'C') {
                Set_CommandEnable(CommandLst.SaveCommand, false);
                Set_CommandEnable(CommandLst.SavePrintCommand, false);
                Set_CommandEnable(CommandLst.DelCommand, false);
            }
        }


        private async void Load_Doc() {
            try {
                IsBusy = true;
                if (Rove.wStatus == 'O') {
                    GetDocumentByRefRidRp _agentRp = await _repository.GetDocumentByRefRid(new GetDocumentByRefRidRt() {
                        pRefRID = Convert.ToInt64(RoveAgent.wAgentCodeIn),
                        pCategory = FileCategory.AGENT.ToString()
                    });

                    if (_agentRp.msg == "OK") {
                        AgentDocList = new ObservableCollection<GetDocumentByRefRidResult>();
                        List<GetDocumentByRefRidResult> _lst = new List<GetDocumentByRefRidResult>(_agentRp.wLst);
                        //轉類型
                        ChangNotInFileTypeLstToOther(_lst);
                        AgentDocList = new ObservableCollection<GetDocumentByRefRidResult>(_lst);
                    } else {
                        AgentDocList = new ObservableCollection<GetDocumentByRefRidResult>();
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _agentRp.msg);
                    }

                    if (RovePlayer != null) {
                        GetDocumentByRefRidRp _playerRp = await _repository.GetDocumentByRefRid(new GetDocumentByRefRidRt() {
                            pRefRID = Convert.ToInt64(RovePlayer.wCustomerRid),
                            pCategory = FileCategory.CUSTOMER.ToString()
                        });

                        if (_playerRp.msg == "OK") {
                            PlayerDocList = new ObservableCollection<GetDocumentByRefRidResult>();
                            List<GetDocumentByRefRidResult> _lst = new List<GetDocumentByRefRidResult>(_playerRp.wLst);
                            //轉類型
                            ChangNotInFileTypeLstToOther(_lst);
                            PlayerDocList = new ObservableCollection<GetDocumentByRefRidResult>(_lst);
                        } else {
                            PlayerDocList = new ObservableCollection<GetDocumentByRefRidResult>();
                            ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _playerRp.msg);
                        }
                    }

                } else {
                    // Get From save Doc RowID from Rove Tran
                }

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);

            } finally {
                IsBusy = false;
            }
        }

        private async void __UcAgentCodeVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            try {
                //var obj = (UcAgentViewModel)sender;
                //if (e.PropertyName == "AgentData" && Rove != null && obj.AgentData != null) {
                //    //Rove.wAgentEName = obj.AgentData.wEName;
                //    //Rove.wAgentCName = obj.AgentData.wCName;
                //    Rove.wAgentCodeIn = obj.AgentData.wAgentCodeIn;
                //    Rove.wAgentCode_Display = obj.AgentData.wAgentCode_Display;
                //    UcCustomerVM.wAgentCodeIn = obj.AgentData.wAgentCodeIn;
                //    if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                //        GetRoveListRp _u = await _repository.GetRoveListAsync(
                //        new GetRoveListRt {
                //            pAgentCodeIn = obj.AgentData.wAgentCodeIn,
                //            pIsBlacklist = ' ',
                //            pRowID = 0
                //        });
                //        if (_u.wLst.Count() > 0) {
                //            GetRoveListResult result = _u.wLst.OrderByDescending(x => x.wUpdDt).FirstOrDefault() as GetRoveListResult;
                //            Rove.wAgentLastName = result.wAgentLastName;
                //            Rove.wAgentFirstName = result.wAgentFirstName;
                //            Rove.wAgentCName = result.wAgentCName;
                //            Rove.wAgentEName = result.wAgentEName;
                //        }
                //    }
                //}

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }
        }

        private async void __ucCustomerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            try {
                var obj = (UcCustomerViewModel)sender;
                switch (e.PropertyName) {
                    case "wRefRID":
                        GetRoveIdentity_ByRefRIDRp _rp = await _repository.GetRoveIdentity_ByRefRIDAsync(new GetRoveIdentity_ByRefRIDRt {
                            pRefRID = obj.wCustomerRID.ToString(),
                            pIDNo = obj.wIDNo,
                            pDate = Rove.wDate,
                            pType = "PLAYER"
                        });

                        if (_rp.wRecordCount > 0) {
                            RovePlayer = _rp.wLst.FirstOrDefault().CastWithPropertyNames<GetRoveIdentity_ByTranNoResult>();
                            RovePlayer.RecordState = "U";
                            Rove.wRovePlayerRowId = RovePlayer.RowID;
                        } else {
                            _rp = await _repository.GetRoveIdentity_ByRefRIDAsync(new GetRoveIdentity_ByRefRIDRt {
                                pRefRID = obj.wCustomerRID.ToString(),
                                pIDNo = obj.wIDNo,
                                pDate = null,
                                pType = "PLAYER"
                            });

                            if (_rp.wRecordCount > 0) {
                                RovePlayer = _rp.wLst.FirstOrDefault().CastWithPropertyNames<GetRoveIdentity_ByTranNoResult>();
                                RovePlayer.RecordState = "I";
                                RovePlayer.wStatus = 'A';
                                RovePlayer.wDate = Rove.wDate;
                                RovePlayer.RowID = 0;
                            } else {
                                RovePlayer.wCustomerRid = obj.wCustomerRID;
                                RovePlayer.wDate = Rove.wDate;
                                RovePlayer.wType = "PLAYER";
                                RovePlayer.RecordState = "I";
                                RovePlayer.wStatus = 'A';
                                RovePlayer.RowID = 0;
                            }
                        }

                        break;
                    //case "wCustCName":
                    //    Rove.wCustCName = obj.wCustCName;
                    //    break;
                    case "IsFocusText":
                        if (Rove.wAgentCodeIn == null) {
                            ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wAgent));
                        }
                        break;
                }

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }
        }

        private void OnAddNewAgentDocCommand() {
            try {
                if (RoveAgent != null) {
                    Check_ActionCodeProcess("UPDATE", new UploadFileModel() {
                        wRefRID = RoveAgent.wAgentCodeIn,
                        wCategory = FileCategory.AGENT.ToString(),
                        wRefTable = "mAgent",
                        //pShowType = FileType.ID | FileType.APPLICATION | FileType.PASSPORT | FileType.PHOTO | FileType.SIGNATURE | FileType.OTHER,
                        pShowType = FileType.ID | FileType.PASSPORT,
                        wType = AgentFilterDocFileType,
                        bActionType = ActionType.INSERT
                    }, ViewModelCode.POPUPUPLOADFILE);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        private void OnAddNewPlayerDocCommand() {
            try {
                if (RovePlayer != null) {
                    Check_ActionCodeProcess("UPDATE", new UploadFileModel() {
                        wRefRID = RovePlayer.wCustomerRid.ToString(),
                        wCategory = FileCategory.CUSTOMER.ToString(),
                        wRefTable = "mCustomer",
                        //pShowType = FileType.ID | FileType.APPLICATION | FileType.PASSPORT | FileType.PHOTO | FileType.SIGNATURE | FileType.OTHER,
                        pShowType = FileType.ID | FileType.PASSPORT,
                        wType = PlayerFilterDocFileType,
                        bActionType = ActionType.INSERT
                    }, ViewModelCode.POPUPUPLOADFILE);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        private bool DoChecking() {
            bool _rtn = false;

            try {
                DataList<GetRoveDtlListResult> UpdateRoveData = RoveDtlDataList.GetChange();
                var _allowEmptyStaffNo = false;

                switch (Rove.wCompNo) {

                    case 21:
                    case 24:
                    case 10:
                    case 20:
                    case 17:
                    case 29:
                        //21 銀河1,  24 銀河2, 10星際,20 星際(營運)(+ 17 星際3f)
                        //P_InputStream = __currDirectory + "PDFTemplate\\Rove_CEG.pdf";
                        _allowEmptyStaffNo = false;
                        break;
                    case 50:
                    case 28:
                    case 80:
                    case 23:
                        //50 威尼斯, 28 金沙城,  23 四季, 80 金沙,
                        _allowEmptyStaffNo = false;
                        break;
                    case 70:
                    case 22:
                    case 60:
                    case 18:
                    case 61:
                        //70 永利2, 22 永利鉅星 (+60	永利1 ,18	永利3)
                        _allowEmptyStaffNo = true;
                        break;
                    case 16:
                    case 19:
                        //16 MGM, 19 MGM33,
                        _allowEmptyStaffNo = false;
                        break;
                    case 90:
                    case 27:
                        //90 新濠, 27 新濠30 
                        _allowEmptyStaffNo = false;
                        break;
                    case 15:
                    case 40:
                    case 25:
                    case 26:
                        //15 蘭桂坊, 40 新葡京, 26 25 凱旋門1 & 21 
                        _allowEmptyStaffNo = false;
                        break;
                    default:
                        _allowEmptyStaffNo = false;
                        break;
                }

                _rtn = DoValidation(new Dictionary<string, bool>() {

                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wAgent),  string.IsNullOrEmpty(RoveAgent.wAgentCodeIn) },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wAgent + Lang.wBirthDate), RoveAgent.wBirthDate == null },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wAgent + Lang.wBirthNationality), string.IsNullOrEmpty(RoveAgent.wBirthPlace) },
                        //{string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wAgent + Lang.wBuilding), string.IsNullOrEmpty(RoveAgent.wBuilding) },
                        //{string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wAgent + Lang.wCity), string.IsNullOrEmpty(RoveAgent.wCity) },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wAgent + Lang.wCountry), string.IsNullOrEmpty(RoveAgent.wCountry) },
                        //{string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wAgent + Lang.wDoorNo), string.IsNullOrEmpty(RoveAgent.wDoorNo) },
                        //{string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wAgent + Lang.wFlat), string.IsNullOrEmpty(RoveAgent.wFlat) },
                        //{string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wAgent + Lang.wFloor), string.IsNullOrEmpty(RoveAgent.wFloor) },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wAgent + Lang.wGender), (RoveAgent.wGender == '\0' || RoveAgent.wGender == ' ') },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wAgent + Lang.txtIDExpireDate), RoveAgent.wIDExpiryDate == null },
                        {Lang.wAgent + Lang.txt__msgRenewID, RoveAgent.wIDExpiryDate < Rove.wDate },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wAgent + Lang.txtIDIssuedCountry), string.IsNullOrEmpty(RoveAgent.wIDIssuePlace) },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wAgent + Lang.wIDNo), string.IsNullOrEmpty(RoveAgent.wIDNo) },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wAgent + Lang.wIDType), string.IsNullOrEmpty(RoveAgent.wIDType) },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wAgent + Lang.txtOther + Lang.wIDType), RoveAgent.wIDType=="OTHERS" && string.IsNullOrEmpty(RoveAgent.wOtherIDType) },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wAgent + Lang.wNationality), string.IsNullOrEmpty(RoveAgent.wNationality) },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wAgent + Lang.wOccupation), string.IsNullOrEmpty(RoveAgent.wOccupation) },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wAgent + Lang.wProfessionType), string.IsNullOrEmpty(RoveAgent.wProfessionType) },
                        //{string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wAgent + Lang.txtOther + Lang.wProfessionType), RoveAgent.wProfessionType == "99" && string.IsNullOrEmpty(RoveAgent.wOtherProfessionType) },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wAgent + Lang.wProvince), string.IsNullOrEmpty(RoveAgent.wProvince) },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wAgent + Lang.wStreet), string.IsNullOrEmpty(RoveAgent.wStreet) },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wAgent + Lang.wCName), string.IsNullOrEmpty(RoveAgent.wCName) },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wAgent + Lang.wEName), string.IsNullOrEmpty(RoveAgent.wEName) },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wAgent + Lang.txtFirstName), string.IsNullOrEmpty(RoveAgent.wEFirstName) },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wAgent + Lang.txtLastName), string.IsNullOrEmpty(RoveAgent.wELastName) },

                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtCustomer), Rove.wHasThirdParty == 'Y' && RovePlayer.wCustomerRid == null },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtCustomer + Lang.wBirthDate), Rove.wHasThirdParty == 'Y' && RovePlayer.wBirthDate == null },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtCustomer + Lang.wBirthNationality), Rove.wHasThirdParty == 'Y' && string.IsNullOrEmpty(RovePlayer.wBirthPlace) },
                        //{string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtCustomer + Lang.wBuilding), Rove.wHasThirdParty == 'Y' && string.IsNullOrEmpty(RovePlayer.wBuilding) },
                        //{string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtCustomer + Lang.wCity), Rove.wHasThirdParty == 'Y' && string.IsNullOrEmpty(RovePlayer.wCity) },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtCustomer + Lang.wCountry), Rove.wHasThirdParty == 'Y' && string.IsNullOrEmpty(RovePlayer.wCountry) },
                        //{string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtCustomer + Lang.wDoorNo), Rove.wHasThirdParty == 'Y' && string.IsNullOrEmpty(RovePlayer.wDoorNo) },
                        //{string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtCustomer + Lang.wFlat), Rove.wHasThirdParty == 'Y' && string.IsNullOrEmpty(RovePlayer.wFlat) },
                        //{string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtCustomer + Lang.wFloor), Rove.wHasThirdParty == 'Y' && string.IsNullOrEmpty(RovePlayer.wFloor) },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtCustomer + Lang.wGender), Rove.wHasThirdParty == 'Y' && (RovePlayer.wGender == '\0' || RovePlayer.wGender == ' ') },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtCustomer + Lang.txtIDExpireDate), Rove.wHasThirdParty == 'Y' && RovePlayer.wIDExpiryDate == null },
                        {Lang.txtCustomer + Lang.txt__msgRenewID, Rove.wHasThirdParty == 'Y' && RovePlayer.wIDExpiryDate < Rove.wDate },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtCustomer + Lang.txtIDIssuedCountry), Rove.wHasThirdParty == 'Y' && string.IsNullOrEmpty(RovePlayer.wIDIssuePlace) },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtCustomer + Lang.wIDNo), Rove.wHasThirdParty == 'Y' && string.IsNullOrEmpty(RovePlayer.wIDNo) },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtCustomer + Lang.wIDType), Rove.wHasThirdParty == 'Y' && string.IsNullOrEmpty(RovePlayer.wIDType) },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtCustomer + Lang.txtOther + Lang.wIDType), Rove.wHasThirdParty == 'Y' && RovePlayer.wIDType=="OTHERS" && string.IsNullOrEmpty(RovePlayer.wOtherIDType) },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtCustomer + Lang.wNationality), Rove.wHasThirdParty == 'Y' && string.IsNullOrEmpty(RovePlayer.wNationality) },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtCustomer + Lang.wOccupation), Rove.wHasThirdParty == 'Y' && string.IsNullOrEmpty(RovePlayer.wOccupation) },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtCustomer + Lang.wProfessionType), Rove.wHasThirdParty == 'Y' && string.IsNullOrEmpty(RovePlayer.wProfessionType) },
                        //{string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtCustomer + Lang.txtOther + Lang.wProfessionType), Rove.wHasThirdParty == 'Y' && RovePlayer.wProfessionType == "99" && string.IsNullOrEmpty(RovePlayer.wOtherProfessionType) },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtCustomer + Lang.wProvince), Rove.wHasThirdParty == 'Y' && string.IsNullOrEmpty(RovePlayer.wProvince) },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtCustomer + Lang.wStreet), Rove.wHasThirdParty == 'Y' && string.IsNullOrEmpty(RovePlayer.wStreet) },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtCustomer + Lang.wCName), Rove.wHasThirdParty == 'Y' && string.IsNullOrEmpty(RovePlayer.wCName) },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtCustomer + Lang.wEName), Rove.wHasThirdParty == 'Y' && string.IsNullOrEmpty(RovePlayer.wEName) },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtCustomer + Lang.txtFirstName), Rove.wHasThirdParty == 'Y' && string.IsNullOrEmpty(RovePlayer.wEFirstName) },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtCustomer + Lang.txtLastName), Rove.wHasThirdParty == 'Y' && string.IsNullOrEmpty(RovePlayer.wELastName) },

                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtTranAmt10k), UpdateRoveData.Where(m => m.wAmount < 0).Any() },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.global_txtAmountHKD10K), UpdateRoveData.Where(m => m.wAmountHKD < 0).Any() },
                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wCurrCode), UpdateRoveData.Where(m => string.IsNullOrEmpty(m.wCurrCode)).Any() },

                        {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtStaffNo), !_allowEmptyStaffNo && string.IsNullOrEmpty(Rove.wStaffNo) },
                    });
            } catch (Exception _ex) {
                throw _ex;
            }

            return _rtn;
        }

        public override bool Before_PrintCommand() {
            return Before_SaveCommand();
        }

        public override bool Before_SaveCommand() {
            return DoChecking();
        }

        public override void Run_SaveCommand() {
            try {

                if (_isSavePrint)
                    Rove.wStatus = 'C';

                SaveRove();
                base.Run_SaveCommand();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }

        }

        public override void Run_DelCommand() {
            try {
                DelRove();
                base.Run_DelCommand();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        public override bool Before_SavePrintCommand() {
            return Before_SaveCommand();
        }

        public override void Run_SavePrintCommand() {
            _isSavePrint = true;
            Run_SaveCommand();
            Run_PrintCommand();
            base.Run_SavePrintCommand();
        }

        public override void Run_PrintCommand() {
            try {
                PrintPDF();
                base.Run_PrintCommand();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }

        }

        private ICommand __DelCommand;
        public ICommand DelCommand {
            get {
                if (__DelCommand == null) {
                    __DelCommand = new RelayCommand<object>((param) => Del_Data((GetRoveDtlListResult)param));
                }
                return __DelCommand;
            }
        }

        private void Del_Data(GetRoveDtlListResult pItem) {
            RoveDtlDataList.Remove(pItem);
        }

        private ICommand __AddCommand;
        public ICommand AddCommand {
            get {
                if (__AddCommand == null) {
                    __AddCommand = new RelayCommand<object>((param) => Insert_Data((GetRoveDtlListResult)param));
                }
                return __AddCommand;
            }
        }
        private void OnDeleteAgentDocCommand(GetDocumentByRefRidResult doc) {
            Check_ActionCodeProcess("DELETE", new ModelBase() { bData = doc }, ViewModelCode.POPUPUPLOADFILE);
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

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            try {
                switch (pFunctionCd) {
                    case ViewModelCode.POPUPUPLOADFILE:
                        if (pActionType == "DELETE") {
                            DeleteAgentDoc(pParam.bData);
                        } else {
                            CreatePopup("RollsMary.Base.dll", "RollsMary.Base.View.Popup.PopupUploadFileView", ViewModelCode.POPUPUPLOADFILE, pParam, true, pParam.bActionType);
                        }
                        break;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }
        }

        private void OnDownLoadAgentDocCommand(GetDocumentByRefRidResult param) {
            DownLoadAgentDoc(param);
        }

        private void DownLoadAgentDoc(object bData) {
            try {
                var obj = bData as GetDocumentByRefRidResult;
                if (obj != null && obj.wFileData != null && obj.wFileData.ToArray().Length > 0) {
                    var dialog = new SaveFileDialog {
                        FileName = obj.wDocName,
                        DefaultExt = "." + obj.wDocExt,
                        Filter = string.Format("{0}|*.{0}|{1} (*.*)|*.*", obj.wDocExt, Lang.txtAllFiles),
                        FilterIndex = 1
                    };
                    if (dialog.ShowDialog() ?? false) {
                        try {
                            MemoryStream _ms = new MemoryStream(obj.wFileData.ToArray());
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
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }
        }

        private async void DeleteAgentDoc(object bData) {
            try {
                var obj = bData as GetDocumentByRefRidResult;
                var rp = await _repository.SetDocumentAsync(new SetDocument_AgentRt() {
                    pDocumentModel = new GetDocumentResult[] { new GetDocumentResult() { RowID = obj.RowID, wStatus = obj.wStatus } },
                    bActionType = 'D',
                    bMainCompNo = LoginInfo.wCompMainNo
                });
                if (rp.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                    Load_Doc();
                } else {
                    ShowMessage(DialogType.Error, rp.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }
        }

        private void Insert_Data(GetRoveDtlListResult pItem = null) {
            try {
                RoveDtlDataList.Add(new GetRoveDtlListResult() {
                    wAgentCodeIn = Rove.wAgentCodeIn,
                    wAgentCode_Display = Rove.wAgentCode_Display,
                    wAmount = 0,
                    wCompNo = Rove.wCompNo,
                    wBankConc = string.Empty,
                    wCurDateTime = DateTime.Now,
                    wIsVoid = 'N',
                    wUpdBy = LoginInfo.wUserRid ?? 0,
                    wUpdByName = LoginInfo.wUserId,
                    wUpdDt = DateTime.Now,
                    wTranNo = Rove.RowID.ToString(),
                    wRelName = string.Empty,
                    wRefRIDs = string.Empty,
                    wRefTable = string.Empty,
                    wTenderType = string.Empty,
                    wXBR = 'N',
                    wTicketRefNo = string.Empty,
                    wTranType = string.Empty,
                    wAuthBy = UpdateAuthRid,
                    RecordState = "I"
                });

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }
        }


        private async void SaveRove() {
            IsBusy = true;
            try {
                RoveIdentityList = new ObservableCollection<GetRoveIdentity_ByTranNoResult>();
                DataList<GetRoveDtlListResult> UpdateRoveData = RoveDtlDataList.GetChange();
                foreach (var item in UpdateRoveData) {
                    item.wUpdBy = LoginInfo.wUserRid ?? 0;
                    item.wUpdByName = LoginInfo.wUserId;
                    item.wUpdDt = DateTime.Now;
                    item.wAuthBy = UpdateAuthRid;
                }
                List<GetRoveListResult> RoveLst = new List<GetRoveListResult>();
                Rove.wCompNo = UcCompanyVM.wCompNo;
                Rove.wUpdBy = UpdateUserRid ?? 0;
                Rove.wUpdByName = "";
                Rove.wUpdDt = DateTime.Now;
                Rove.wAuthBy = UpdateAuthRid;
                RoveLst.Add(Rove);

                RoveIdentityList.Add(RoveAgent);

                if (RovePlayer != null && Rove.wHasThirdParty == 'Y' && RovePlayer.wCustomerRid != null) {
                    RovePlayer.wUpdBy = UpdateUserRid ?? 0;
                    RoveIdentityList.Add(RovePlayer);
                } else
                    Rove.wRovePlayerRowId = null;

                SetRoveRp _rp = await _repository.SetRove(new SetRoveRt {
                    RoveLst = RoveLst.ToArray(),
                    RoveDtl = UpdateRoveData.ToArray(),
                    RoveIdentity = RoveIdentityList.ToArray(),
                    bActionType = (ParamIn.bActionType.Equals(ActionType.INSERT)) ? 'I' : 'U',
                    bUsrId = UpdateUserRid.ToString()
                });

                if (_rp.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    base.Run_CloseCommand();
                } else {
                    ShowMessage(DialogType.Error, _rp.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
                throw ex;
            } finally {
                IsBusy = false;
            }
        }

        private async void DelRove() {
            try {
                IsBusy = true;
                foreach (GetRoveDtlListResult item in RoveDtlDataList) {
                    item.wIsVoid = 'Y';
                }
                DataList<GetRoveDtlListResult> UpdateRoveData = RoveDtlDataList.GetChange();
                foreach (var item in UpdateRoveData) {
                    item.wUpdBy = UpdateUserRid ?? 0;
                }

                List<GetRoveListResult> RoveLst = new List<GetRoveListResult>();
                RoveLst.Add(Rove);

                SetRoveRp _rp = await _repository.SetRove(new SetRoveRt {
                    RoveLst = RoveLst.ToArray(),
                    RoveDtl = UpdateRoveData.ToArray(),
                    RoveIdentity = RoveIdentityList.ToArray(),
                    bActionType = 'D',
                    bUsrId = UpdateUserRid.ToString()
                });

                if (_rp.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                    base.Run_CloseCommand();
                } else {
                    ShowMessage(DialogType.Error, _rp.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
                throw ex;
            } finally {
                IsBusy = false;
            }
        }

        private void PrintPDF() {
            try {
                string strExt = "";
                strExt = String.Format("pReport={0}&pRowID={1}&pCompNo={2}&pLineGrp={3}",
                        "ROVERPT", ParamIn.bRowID, Rove.wCompNo, LoginInfo.wLineGrp);
                //AcsShared.Call_ExcelExport(strExt);
                Call_ActiveReport(strExt, base.FunctionCd);
            } catch (Exception ex) {
                throw ex;
            }
        }
        private async void Call_ActiveReport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            IsBusy = true;
            try {

                if (!_isSavePrint) {
                    bool _rtn = await SetPrintStatus();

                    if (_rtn == false) {
                        DoChecking();
                        return;
                    }
                }

                GenAccessTokenRp _rp = await _repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    GetActiveRptRp _grp = await _repository.GetActiveReport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0)
                            throw new Exception(Lang.global_msgNoRecord);

                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.PDF, 0);
                        Run_CloseCommand();
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
                    }

                }

            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
            }
        }

        public async Task<bool> SetPrintStatus() {
            try {
                GetRoveListRt _rt = new GetRoveListRt {
                    pAgentCodeIn = "",
                    pCompNo = 0,
                    pCountry = "",
                    pCustCName = "",
                    pFDate = null,
                    pIsBlacklist = ' ',
                    pSourceOfFund = "",
                    pTDate = null,
                    pRowID = ParamIn.bRowID
                };
                GetRoveListRp _u = _repository.GetRoveList(_rt);
                Rove = _u.wLst.FirstOrDefault();

                if (!DoChecking()) {
                    return false;
                }

                if (Rove != null)
                    if (!_isSavePrint && Rove.wStatus != 'C') {
                        Rove.wStatus = 'C';
                        Rove.wUpdBy = UpdateUserRid ?? 0;
                        Rove.wUpdDt = DateTime.Now;
                        Rove.wAuthBy = UpdateAuthRid;

                        List<GetRoveListResult> RoveLst = new List<GetRoveListResult>();
                        RoveLst.Add(Rove);

                        SetBaseRp _rp = await _repository.SetRoveTran(new SetRoveTranRt {
                            pRoveTranData = RoveLst.ToArray(),
                            pUpdBy = UpdateUserRid,
                            bActionType = 'U'
                        });
                    }

                return true;
            } catch (Exception _ex) {
                throw _ex;
            }
        }

        #region Load Data

        private async void LoadRoveDtlList() {
            IsBusy = true;
            try {
                RoveDtlDataList = new DataList<GetRoveDtlListResult>();

                GetRoveDtlListRp _u = await _repository.GetRoveDtlListAsync(new GetRoveDtlListRt { pTranNo = Rove.wTranNo });

                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                    RoveDtlDataList = new DataList<GetRoveDtlListResult>(_u.wLst);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

        }

        private async void LoadRoveIdentity() {
            IsBusy = true;
            try {
                RoveIdentityList = new ObservableCollection<GetRoveIdentity_ByTranNoResult>();

                GetRoveIdentity_ByTranNoRp _u = await _repository.GetRoveIdentity_ByTranNoAsync(new GetRoveIdentity_ByTranNoRt { pTranNo = Rove.wTranNo });

                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                    //RoveIdentityList = new ObservableCollection<GetRoveIdentity_ByTranNoResult>(_u.wLst);

                    RoveAgent = _u.wLst.Where(m => m.wType == "AGENT").FirstOrDefault();
                    RovePlayer = _u.wLst.Where(m => m.wType == "PLAYER").FirstOrDefault();

                    if (RoveAgent != null) {
                        UcCustomerVM.wAgentCodeIn = RoveAgent.wAgentCodeIn;
                        RoveAgent.RecordState = "U";
                        IsAgentEditable = RoveAgent.wStatus.Equals('A');
                    } else {
                        RoveAgent = new GetRoveIdentity_ByTranNoResult();
                        RoveAgent.RecordState = "I";
                    }

                    if (RovePlayer != null) {
                        UcCustomerVM.wCustomerRID = RovePlayer.wCustomerRid;
                        UcCustomerVM.wCustCName = RovePlayer.wCName;
                        RovePlayer.RecordState = "U";
                        IsPlayerEditable = RovePlayer.wStatus.Equals('A');
                    } else {
                        RovePlayer = new GetRoveIdentity_ByTranNoResult();
                        RovePlayer.RecordState = "I";
                        RovePlayer.wGender = 'M';
                        RovePlayer.wIsBlacklist = 'N';
                        RovePlayer.wType = "PLAYER";
                        RovePlayer.wStreet = "";
                        RovePlayer.wStatus = 'A';
                        RovePlayer.wProvince = "";
                        RovePlayer.wProfessionType = "";
                        RovePlayer.wOccupation = "";
                        RovePlayer.wNationality = "";
                        RovePlayer.wMembershipNo = "";
                        RovePlayer.wIDType = "";
                        RovePlayer.wIDNo = "";
                        RovePlayer.wIDIssuePlace = "";
                        RovePlayer.wFloor = "";
                        RovePlayer.wFlat = "";
                        RovePlayer.wEName = "";
                        RovePlayer.wELastName = "";
                        RovePlayer.wEFirstName = "";
                        RovePlayer.wDoorNo = "";
                        RovePlayer.wCountry = "";
                        RovePlayer.wCName = "";
                        RovePlayer.wCity = "";
                        RovePlayer.wBuilding = "";
                        RovePlayer.wBirthPlace = "";
                        RovePlayer.wOtherIDType = "";
                        RovePlayer.wOtherProfessionType = "";
                    }

                    Load_Doc();
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

        }
        #endregion


        #region Data Binding
        private GetRoveListResult __Rove;
        public GetRoveListResult Rove {
            get { return __Rove; }
            set { Set(() => Rove, ref __Rove, value); }
        }

        private DataList<GetRoveDtlListResult> __RoveDtlDataList;
        public DataList<GetRoveDtlListResult> RoveDtlDataList {
            get { return __RoveDtlDataList; }
            set {
                Set(() => RoveDtlDataList, ref __RoveDtlDataList, value);
            }
        }

        private ObservableCollection<GetRoveIdentity_ByTranNoResult> __RoveIdentityList;
        public ObservableCollection<GetRoveIdentity_ByTranNoResult> RoveIdentityList {
            get { return __RoveIdentityList; }
            set { Set(() => RoveIdentityList, ref __RoveIdentityList, value); }
        }

        private GetRoveIdentity_ByTranNoResult __RovePlayer;
        public GetRoveIdentity_ByTranNoResult RovePlayer {
            get { return __RovePlayer; }
            set { Set(() => RovePlayer, ref __RovePlayer, value); }
        }

        private GetRoveIdentity_ByTranNoResult __RoveAgent;
        public GetRoveIdentity_ByTranNoResult RoveAgent {
            get { return __RoveAgent; }
            set { Set(() => RoveAgent, ref __RoveAgent, value); }
        }

        #endregion

        private UcAgentViewModel _UcAgentCodeVM;
        public UcAgentViewModel UcAgentCodeVM {
            get {
                //Load when using control
                if (_UcAgentCodeVM == null) {
                    _UcAgentCodeVM = new UcAgentViewModel(this.FunctionCd) { VisAgentCodeText = Visibility.Collapsed, isVisRating = Visibility.Collapsed };
                    _UcAgentCodeVM.PropertyChanged += __UcAgentCodeVM_PropertyChanged;
                }
                return _UcAgentCodeVM;
            }
        }


        private UcCustomerViewModel __ucCustomerVM;
        public UcCustomerViewModel UcCustomerVM {
            get {
                if (__ucCustomerVM == null) {
                    __ucCustomerVM = new UcCustomerViewModel() { ShowUpload = false, IsPopImage = false, IsDisplayImageRight = false };
                    __ucCustomerVM.PropertyChanged += __ucCustomerVM_PropertyChanged;
                }
                return __ucCustomerVM;
            }
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtnType == PopupResultType.Success) {
                if (pFunctionCd == ViewModelCode.POPUPUPLOADFILE) {
                    Load_Doc();
                }
            }
        }


    }
}
