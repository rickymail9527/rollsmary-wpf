using GalaSoft.MvvmLight.CommandWpf;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.IO;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media.Imaging;

namespace RollsMary.Base.ViewModel.CRMDashboard {

    public class UCMDAgentListV2ViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UCMDAgentListViewModel>(TypeKey);
        }

        private Service.BaseRepository __repository = new Service.BaseRepository();
        private bool isShowDetails = false;
        private static string DetailCol = "11,12,13,14,15,19,20,21,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46";
        private bool isFirstLoad = true;
        private ObservableCollection<GetMDAgentList_MDD_V2Result> FirstLoadAgentList = new ObservableCollection<GetMDAgentList_MDD_V2Result>();

        public UCMDAgentListV2ViewModel() {

        }
        public RelayCommand<object> PopPageCommand { get; private set; }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCMDAGENTLISTV2;
            ModuleTitle = "";
            TitleName = "";

            base.Set_ViewModel();
        }

        public override void Preload() {
            base.Preload();
        }

        private DateTime __loadDateTime;
        public DateTime LoadDateTime {
            get { return __loadDateTime; }
            set { Set(() => LoadDateTime, ref __loadDateTime, value); }
        }

        private string _Title = Lang.txtAgentLst;
        public string Title { get { return _Title; } set { Set(() => Title, ref _Title, value); } }

        private string _usrID = "";
        public string UsrID { get { return _usrID; } set { Set(() => UsrID, ref _usrID, value); } }

        private string _sort = "DEFAULT";
        public string Sort { get { return _sort; } set { Set(() => Sort, ref _sort, value); } }

        private Visibility __IsShowDtlColumns = Visibility.Collapsed;
        public Visibility IsShowDtlColumns { get { return __IsShowDtlColumns; } set { Set(() => IsShowDtlColumns, ref __IsShowDtlColumns, value); } }

        private Visibility __VisNameColumn = Visibility.Collapsed;

        public Visibility VisNameColumn {
            get { return __VisNameColumn; }
            set { Set(() => VisNameColumn, ref __VisNameColumn, value); }
        }

        private GetMDAgentList_MDD_V2Result _SelectedDataSetAgent;

        public GetMDAgentList_MDD_V2Result SelectedDataSetAgent {
            get {
                return _SelectedDataSetAgent;
            }
            set {
                Set(() => SelectedDataSetAgent, ref _SelectedDataSetAgent, value);


            }
        }

        #region commands

        private RelayCommand<string> __Base_PopPageCommand;
        public RelayCommand<string> Base_PopPageCommand {
            get {
                if (__Base_PopPageCommand == null) {
                    __Base_PopPageCommand = new RelayCommand<string>((param) => CreatePopup_AgentSummary(param));
                }
                return __Base_PopPageCommand;
            }
        }

        public RelayCommand _SearchLstCommand = null;
        public RelayCommand SearchLstCommand {
            get {
                if (_SearchLstCommand == null) {
                    _SearchLstCommand = new RelayCommand(
                       () => this.onSearchAgentLstCommand(),
                      () => true);
                }
                return _SearchLstCommand;
            }
        }

        public RelayCommand _VisSearchPanelCommand = null;
        public RelayCommand VisSearchPanelCommand {
            get {
                if (_VisSearchPanelCommand == null) {
                    _VisSearchPanelCommand = new RelayCommand(
                       () => this.onVisAgentLstCommand(),
                      () => true);
                }
                return _VisSearchPanelCommand;
            }
        }

        public RelayCommand _ShowDetailsCommand = null;
        public RelayCommand ShowDetailsCommand {
            get {
                if (_ShowDetailsCommand == null) {
                    _ShowDetailsCommand = new RelayCommand(
                       () => this.onShowDetailsCommand(),
                      () => true);
                }
                return _ShowDetailsCommand;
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

        private ICommand __contactCommand;
        public ICommand ContactCommand {
            get {
                if (__contactCommand == null) {
                    __contactCommand = new RelayCommand<object>((param) => OnContactCommand(param));
                }
                return __contactCommand;
            }
        }

        //private ICommand __AppointDinnerCommand;
        //public ICommand AppointDinnerCommand {
        //    get {
        //        if (__AppointDinnerCommand == null) {
        //            __AppointDinnerCommand = new RelayCommand<object>((param) => OnAppointDinnerCommand(param));
        //        }
        //        return __AppointDinnerCommand;
        //    }
        //}

        private ICommand __EditMDAgentCommand;
        public ICommand EditMDAgentCommand {
            get {
                if (__EditMDAgentCommand == null) {
                    __EditMDAgentCommand = new RelayCommand<object>((param) => OnEditMDAgent(param));
                }
                return __EditMDAgentCommand;
            }
        }


        //private ICommand __AddAppointDinnerCommand;
        //public ICommand AddAppointDinnerCommand {
        //    get {
        //        if (__AddAppointDinnerCommand == null) {
        //            __AddAppointDinnerCommand = new RelayCommand<object>((param) => AddAppointDinnerCommandAction());
        //        }
        //        return __AddAppointDinnerCommand;
        //    }
        //}

        private ICommand __GiftManageCommand;
        public ICommand GiftManageCommand {
            get {
                if (__GiftManageCommand == null) {
                    __GiftManageCommand = new RelayCommand<object>((param) => GiftManageCommandAction(param));
                }
                return __GiftManageCommand;
            }
        }



        private RelayCommand<object> __ShowMDBossCommand;

        public RelayCommand<object> ShowMDBossCommand {
            get {
                if (__ShowMDBossCommand == null) {
                    __ShowMDBossCommand = new RelayCommand<object>((param) => OnShowMDBossCommand(param));
                }
                return __ShowMDBossCommand;
            }
        }

        private ICommand __CorpEventLstCommand;
        public ICommand CorpEventLstCommand {
            get {
                if (__CorpEventLstCommand == null) {
                    __CorpEventLstCommand = new RelayCommand<object>((param) => CorpEventLstCommandAction(param));
                }
                return __CorpEventLstCommand;
            }
        }

        private RelayCommand<object> __SetSortingCommand;

        public RelayCommand<object> SetSortingCommand {
            get {
                if (__SetSortingCommand == null) {
                    __SetSortingCommand = new RelayCommand<object>((param) => OnSetSortingCommand(param));
                }
                return __SetSortingCommand;
            }
        }

        private RelayCommand<object> __ShowPhotoCommand;

        public RelayCommand<object> ShowPhotoCommand {
            get {
                if (__ShowPhotoCommand == null) {
                    __ShowPhotoCommand = new RelayCommand<object>((param) => OnShowPhotoCommand(param));
                }
                return __ShowPhotoCommand;
            }
        }

        private RelayCommand<object> __ShowReasonCommand;

        public RelayCommand<object> ShowReasonCommand {
            get {
                if (__ShowReasonCommand == null) {
                    __ShowReasonCommand = new RelayCommand<object>((param) => OnShowReasonCommand(param));
                }
                return __ShowReasonCommand;
            }
        }




        #endregion commands

        private GridView __DisplayView_Detail;
        public GridView DisplayView_Detail { get { return __DisplayView_Detail; } set { Set(() => DisplayView_Detail, ref __DisplayView_Detail, value); } }

        private List<object> __DataSet_Detail;
        public List<object> DataSet_Detail {
            get { return __DataSet_Detail; }
            set {
                Set(() => DataSet_Detail, ref __DataSet_Detail, value);
            }
        }

        private Visibility __visSearchPanel = Visibility.Collapsed;
        public Visibility VisSearchPanel { get { return __visSearchPanel; } set { Set(() => VisSearchPanel, ref __visSearchPanel, value); } }

        private Visibility __VisDetailButton = Visibility.Collapsed;
        public Visibility VisDetailButton { get { return __VisDetailButton; } set { Set(() => VisDetailButton, ref __VisDetailButton, value); } }

        private Visibility __VisSearchButton = Visibility.Collapsed;
        public Visibility VisSearchButton { get { return __VisSearchButton; } set { Set(() => VisSearchButton, ref __VisSearchButton, value); } }

        private ObservableCollection<GetMDAgentList_MDD_V2Result> __DataSet_AgentLst_FULL;
        public ObservableCollection<GetMDAgentList_MDD_V2Result> DataSet_AgentLst_FULL { get { return __DataSet_AgentLst_FULL; } set { Set(() => DataSet_AgentLst_FULL, ref __DataSet_AgentLst_FULL, value); } }

        private ObservableCollection<GetMDAgentList_MDD_V2Result> __DataSet_AgentLst;
        public ObservableCollection<GetMDAgentList_MDD_V2Result> DataSet_AgentLst { get { return __DataSet_AgentLst; } set { Set(() => DataSet_AgentLst, ref __DataSet_AgentLst, value); } }

        private List<GetMD_AgentDataAnalysis_V2_Manage_MeetingResult> __DatingDataLst;
        public List<GetMD_AgentDataAnalysis_V2_Manage_MeetingResult> DatingDataLst {
            get {
                if (__DatingDataLst == null) __DatingDataLst = new List<GetMD_AgentDataAnalysis_V2_Manage_MeetingResult>();
                return __DatingDataLst;
            }
            set { Set(() => DatingDataLst, ref __DatingDataLst, value); }
        }


        private List<GetMD_AgentDataAnalysis_V2_Manage_DinnerResult> __DinnerDataLst;
        public List<GetMD_AgentDataAnalysis_V2_Manage_DinnerResult> DinnerDataLst {
            get {
                if (__DinnerDataLst == null) __DinnerDataLst = new List<GetMD_AgentDataAnalysis_V2_Manage_DinnerResult>();
                return __DinnerDataLst;
            }
            set { Set(() => DinnerDataLst, ref __DinnerDataLst, value); }
        }


        private int __RecordCount = 0;
        public int RecordCount { get { return __RecordCount; } set { Set(() => RecordCount, ref __RecordCount, value); } }

        private string __YearMth;
        public string YearMth { get { return __YearMth; } set { Set(() => YearMth, ref __YearMth, value); } }

        private int __GridHeight = 430;
        public int GridHeight { get { return __GridHeight; } set { Set(() => GridHeight, ref __GridHeight, value); } }


        private string __agentListForMeetingAndDinner = string.Empty;
        public string AgentListForMeetingAndDinner { get { return __agentListForMeetingAndDinner; } set { Set(() => AgentListForMeetingAndDinner, ref __agentListForMeetingAndDinner, value); } }

        private SearchPanelV2ViewModel __spV2;
        public SearchPanelV2ViewModel SearchPanelVM {
            get {
                if (__spV2 == null) {
                    __spV2 = new SearchPanelV2ViewModel(this.FunctionCd);
                }
                return __spV2;
            }
        }

        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.UseNewStyle = true;
                    //_UcPagerVM.PageSize = 40;
                    _UcPagerVM.PageSize = 10;
                    _UcPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        private string __HideColumns = DetailCol;

        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        private string __role;
        public string Role {
            get { return __role; }
            set { Set(() => Role, ref __role, value); }
        }

        private long __teamRID;
        public long TeamRID {
            get { return __teamRID; }
            set { Set(() => TeamRID, ref __teamRID, value); }
        }

        private string __agentListStr;
        public string AgentListStr {
            get { return __agentListStr; }
            set {
                Set(() => AgentListStr, ref __agentListStr, value);
                if (AgentListStr == "")
                    DataSetFilter(DataSet_AgentLst_FULL, false);
                else
                    UcPagerVM.PageNum = 1;

            }
        }

        private void onSearchAgentLstCommand() {
            UcPagerVM.PageNum = 1;
            LoadAgentLst();
            //LoadDating();
            //LoadDining();

        }

        private void onShowDetailsCommand() {
            isShowDetails = !isShowDetails;
            HideColumns = isShowDetails ? "" : DetailCol;
            IsShowDtlColumns = IsShowDtlColumns == Visibility.Collapsed ? Visibility.Visible : Visibility.Collapsed;
        }

        private void onVisAgentLstCommand() {
            VisSearchPanel = VisSearchPanel == Visibility.Collapsed ? Visibility.Visible : Visibility.Collapsed;
        }

        private void UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "SortParam")
                Sort = _UcPagerVM.SortParam;

            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    DataSetFilter(DataSet_AgentLst_FULL, true);
                    break;
            }
        }

        private async void LoadAgentLst() {
            try {
                this.IsBusy = true;

                GetMDAgentSearchRt _rt = new GetMDAgentSearchRt();
                _rt.pUsrID = UsrID;
                _rt.pSearchXML = SearchPanelVM.GetSearchXML();
                _rt.pAgentList = AgentListForMeetingAndDinner;
                _rt.pYearMth = YearMth;
                _rt.bSort = "|w" + Sort + "|";
                _rt.bPageNum = UcPagerVM.PageNum;
                _rt.bPageSize = UcPagerVM.PageSize;
                _rt.pRole = Role;
                _rt.pTeamRID = TeamRID;
                _rt.pSizeType = 'S';

                GetMDAgentList_MDD_V2Rp _rp = await __repository.GetMDAgentList_MDD_V2(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        DataSet_AgentLst_FULL = new ObservableCollection<GetMDAgentList_MDD_V2Result>(_rp.wLst);

                        (from p in DataSet_AgentLst_FULL select p).ToList()
                                        .ForEach(x => x.wPhotoImage = LoadImage(x.wPhoto));


                        UcPagerVM.RecordCount = DataSet_AgentLst_FULL.FirstOrDefault().wCnt ?? 0;

                        DataSetFilter(DataSet_AgentLst_FULL, true);


                        if (isFirstLoad) {
                            // FirstLoadAgentList = DataSet_AgentLst_FULL.Select(a => a.wAgentCodeIn).Aggregate((current, next) => current + "," + next) ?? string.Empty;
                            // FirstLoadAgentList = string.Join(",", FirstLoadAgentList.Split(',').Distinct()).Trim(',');
                            FirstLoadAgentList = DataSet_AgentLst_FULL;
                            isFirstLoad = false;
                        }

                    } else {
                        if (DataSet_AgentLst_FULL != null) {
                            DataSet_AgentLst_FULL.Clear();
                            DataSet_AgentLst.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        UcPagerVM.RecordCount = 0;
                    }

                    LoadDateTime = DateTime.UtcNow.AddHours(8);

                    //LoadDating();
                    //LoadDining();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }

            } finally {
                this.IsBusy = false;
            }
        }

        //private async void LoadDating() {

        //    GetMD_AgentDataAnalysis_V2Rt __request = new GetMD_AgentDataAnalysis_V2Rt() {
        //        pUsrRid = Convert.ToInt64(UsrID),
        //        pYearMonth = YearMth,
        //        pLineGrp = LoginInfo.wLineGrp,
        //        pRole = Role
        //    };


        //    try {

        //        GetMD_AgentDataAnalysis_V2_Manage_MeetingRp _u = await __repository.GetMD_AgentDataAnalysis_V2_Manage_MeetingAsync(__request);
        //        DatingDataLst = new List<GetMD_AgentDataAnalysis_V2_Manage_MeetingResult>();
        //        if (_u.msg == "OK" && _u.wLst != null && _u.wLst.Count() > 0) {
        //            DatingDataLst = _u.wLst.ToList();

        //        }
        //    } catch (System.Exception _ex) {
        //        ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
        //    }
        //}

        //private async void LoadDining() {
        //    GetMD_AgentDataAnalysis_V2Rt __request = new GetMD_AgentDataAnalysis_V2Rt() {
        //        pUsrRid = Convert.ToInt64(UsrID),
        //        pYearMonth = YearMth,
        //        pLineGrp = LoginInfo.wLineGrp,
        //        pRole = Role
        //    };


        //    try {

        //        GetMD_AgentDataAnalysis_V2_Manage_DinnerRp _u = await __repository.GetMD_AgentDataAnalysis_V2_Manage_DinnerAsync(__request);
        //        DinnerDataLst = new List<GetMD_AgentDataAnalysis_V2_Manage_DinnerResult>();
        //        if (_u.msg == "OK" && _u.wLst != null && _u.wLst.Count() > 0) {
        //            DinnerDataLst = _u.wLst.ToList();


        //        }
        //    } catch (System.Exception _ex) {
        //        ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
        //    }
        //}



        private BitmapImage LoadImage(System.Data.Linq.Binary imageBin) {
            BitmapImage wPhoto;
            var defaultImage = new Image {
                Source = new BitmapImage(
                    new Uri(
                        "pack://application:,,,/RollsMary.Share;Component/Resources/Images/DefaultPhoto.png"))
            };
            wPhoto = defaultImage.Source as BitmapImage;

            if (imageBin != null) {
                byte[] imageData = imageBin.ToArray();
                if (imageData == null || imageData.Length == 0) return null;
                var image = new BitmapImage();
                using (var mem = new MemoryStream(imageData)) {
                    mem.Position = 0;
                    image.BeginInit();
                    image.CreateOptions = BitmapCreateOptions.PreservePixelFormat;
                    image.CacheOption = BitmapCacheOption.OnLoad;
                    image.UriSource = null;
                    image.StreamSource = mem;
                    image.EndInit();
                }
                wPhoto = image;
            }

            return wPhoto;
        }

        private async void OnShowMDBossCommand(object pData) {

            var defaultImage = new Image {
                Source = new BitmapImage(
                    new Uri(
                        "pack://application:,,,/RollsMary.Share;Component/Resources/Images/DefaultPhoto.png"))
            };

            if (((GetMDAgentList_MDD_V2Result)pData).wMDBossPhotoImage == null) {

                GetMDBossPhoto_ByAgentCodeInRp _u = await __repository.GetMDBossPhoto_ByAgentCodeIn(new GetMDBossPhoto_ByAgentCodeInRt { pAgentCodeIn = ((GetMDAgentList_MDD_V2Result)pData).wAgentCodeIn, pSizeType = 'O' });
                if (_u.wRecordCount > 0) {
                    ((GetMDAgentList_MDD_V2Result)pData).wMDBossPhotoImage = LoadImage(_u.wLst.FirstOrDefault().wFileData);
                } else {

                    ((GetMDAgentList_MDD_V2Result)pData).wMDBossPhotoImage = defaultImage.Source as BitmapImage;
                }
            }
        }

        private void OnSetSortingCommand(object pData) {

            if (pData.ToString() == "wCName") {
                if (VisNameColumn == Visibility.Collapsed) {
                    Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.MD_ACCOUNTDATAANALYSISV2, bType = "VisNameColumn" }, ViewModelCode.MD_ACCOUNTDATAANALYSISV2);
                    return;
                }
            }
            
                if (pData.ToString() == this.Sort.Replace("_Desc", "")) {
                if (this.Sort.Contains("_Desc"))
                    this.Sort = pData.ToString();
                else
                    this.Sort = pData.ToString() + "_Desc";

            } else {
                this.Sort = pData.ToString();
            }

            DataSetFilter(DataSet_AgentLst_FULL, true);
        }

        private void OnDialCommand(object pRecord) {
            GetMDAgentList_MDD_V2Result AgentResult = (GetMDAgentList_MDD_V2Result)pRecord;

            bool rtnResult = false;
            rtnResult = CreatePopup(typeof(RollsMary.Base.View.Popup.PopupIVRView), "ChnageIVRPWD", new RollsMary.Base.Model.ActionByModel() {
                IVRType = IVRType.CALL_AGENT,
                pAgentCodeIn = AgentResult.wAgentCodeIn,
                pUpLvlAgentCodeIn = AgentResult.wAgentCodeIn,
                pType = "AGENT"
            });
            if (rtnResult)
                base.Run_CloseCommand(PopupResultType.Success);
        }

        private void OnContactCommand(object pRecord) {
            GetMDAgentList_MDD_V2Result AgentResult = (GetMDAgentList_MDD_V2Result)pRecord;
            // CreatePopup(typeof(PopupAgentContactListView), "", new ModelBase() { bAgentCodeIn = AgentResult.wAgentCodeIn }, true);
            // CreatePopup_AgentContact(AgentResult.wAgentCodeIn);
            // OP#17308  Feature [市場部系統] 加入約會記錄頁面  Branch:MD-V2 20180326
            CreatePopup_ContactTranLstView(AgentResult.wAgentCodeIn);
        }

        //private void OnAppointDinnerCommand(object pRecord) {
        //    GetMDAgentList_MDD_V2Result AgentResult = (GetMDAgentList_MDD_V2Result)pRecord;
        //    CreatePopup_AgentAppointDinnerView(AgentResult);
        //}

        private void OnEditMDAgent(object pRecord) {
            GetMDAgentList_MDD_V2Result AgentResult = (GetMDAgentList_MDD_V2Result)pRecord;
            //CreatePopup("RollsMary.Marketing.dll", "RollsMary.Marketing.View.MDAgentInfoDtlView", ViewModelCode.MDAGENTINFODTL, new ModelBase() { bActionType = ActionType.INSERT, bRowID = 0, bAgentCodeIn = AgentResult.wAgentCodeIn }, true, ActionType.EDIT, true, true, true);
            //CreatePage("RollsMary.Marketing.dll", "RollsMary.Marketing.View.MDAgentInfoDtlView", ViewModelCode.MDAGENTINFODTL, new ModelBase() { bAgentCodeIn = AgentResult.wAgentCodeIn });

            //CreatePopup(typeof(RollsMary.Base.View.Popup.PopupRemarkView), "", new ModelBase() { bActionType = ActionType.INSERT, bRowID = 0, bAgentCodeIn = AgentResult.wAgentCodeIn }, false, ActionType.NONE, true, false, true, ScrollBarVisibility.Hidden);
            //CreatePopup_MDAgentInfo(AgentResult.wAgentCodeIn);

            MDAgentInfoModel _mdAgentInfoModel = new MDAgentInfoModel {
                AgentCodeIn = AgentResult.wAgentCodeIn,
                AgentCode_Display = AgentResult.wAgentCode_Display,
                AgentCName = AgentResult.wCName
            };

            CreatePopup("RollsMary.Marketing.dll", "RollsMary.Marketing.View.PopUp.PopUpMDAgentInfoDtlCefView", "PopUpMDAgentInfoDtlCefView", new ModelBase() { bData = _mdAgentInfoModel }, true, ActionType.UPDATE, true, false);
        }


        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            switch (pFunctionCd) {
                case ViewModelCode.MDAGENTINFODTL:
                    CreatePage("RollsMary.Marketing.dll", "RollsMary.Marketing.View.MDAgentInfoDtlView", ViewModelCode.MDAGENTINFODTL, new ModelBase() { bAgentCodeIn = pParam.bAgentCodeIn });
                    break;

                case ViewModelCode.MD_ACCOUNTDATAANALYSISV2:
                    if (pActionType == "SEARCH_SECRET" && pParam.bType == "VisNameColumn")
                    VisNameColumn = Visibility.Visible;
                    break;

            }
        }
        private void AddAppointDinnerCommandAction() {
            CreatePopup_AgentAppointDinnerView();
        }

        private void GiftManageCommandAction(object pRecord) {
            GetMDAgentList_MDD_V2Result AgentResult = (GetMDAgentList_MDD_V2Result)pRecord;
            CreatePopup("RollsMary.Marketing.dll", "RollsMary.Marketing.View.GiftLstView", "MEMBERCARD_RTN", new ModelBase() { bAgentCodeIn = AgentResult.wAgentCodeIn }, true, ActionType.EDIT, true, false);
        }

        private void CorpEventLstCommandAction(object pRecord) {
            GetMDAgentList_MDD_V2Result AgentResult = (GetMDAgentList_MDD_V2Result)pRecord;
            CreatePopup("CRM.Marketing.dll", "CRM.Marketing.View.CorpEventLstView", "CORPEVENTLST", new ModelBase() { bAgentCodeIn = AgentResult.wAgentCodeIn }, true, ActionType.PREVIEW, true, false);
        }

        public void SetViewSize(bool pIsShowChart) {

            if (pIsShowChart) {
                GridHeight = 340;
                UcPagerVM.PageSize = 10;

            } else {

                GridHeight = 545;
                UcPagerVM.PageSize = 17;
            }

            UcPagerVM.PageNum = 1;
        }

        private void DataSetFilter(ObservableCollection<GetMDAgentList_MDD_V2Result> pDataSet_AgentLst_FULL, bool pIsReload = false) {
            if (pDataSet_AgentLst_FULL != null) {

                var sortkey = typeof(GetMDAgentList_MDD_V2Result).GetProperty(Sort.Replace("_Desc", ""));

                if (sortkey == null) {
                    sortkey = typeof(GetMDAgentList_MDD_V2Result).GetProperty("wAgentCode_Display");
                }

                if (!string.IsNullOrEmpty(AgentListStr)) {
                    List<String> _agentList = AgentListStr.Split(',').ToList();
                    DataSet_AgentLst = new ObservableCollection<GetMDAgentList_MDD_V2Result>(pDataSet_AgentLst_FULL.Where(p => _agentList.Contains(p.wAgentCodeIn)));
                } else {
                    if (pIsReload) {
                        DataSet_AgentLst = new ObservableCollection<GetMDAgentList_MDD_V2Result>(DataSet_AgentLst_FULL);
                    } else {
                        DataSet_AgentLst.Clear();
                        UcPagerVM.RecordCount = 0;
                        return;
                    }
                    //if (DataSet_AgentLst != null)
                    //  DataSet_AgentLst.Clear();
                }

                UcPagerVM.RecordCount = DataSet_AgentLst.Count;

                if (Sort.Contains("_Desc")) {
                    DataSet_AgentLst = new ObservableCollection<GetMDAgentList_MDD_V2Result>(DataSet_AgentLst.OrderByDescending(o => sortkey.GetValue(o, null)).Skip((UcPagerVM.PageNum - 1) * UcPagerVM.PageSize).Take(UcPagerVM.PageSize));
                } else {
                    DataSet_AgentLst = new ObservableCollection<GetMDAgentList_MDD_V2Result>(DataSet_AgentLst.OrderBy(o => sortkey.GetValue(o, null)).Skip((UcPagerVM.PageNum - 1) * UcPagerVM.PageSize).Take(UcPagerVM.PageSize));
                }

                SelectedDataSetAgent = DataSet_AgentLst.FirstOrDefault();
            }
        }

        //private void DataSetAgentFilter() {
        //    if (IsBusy)
        //        return;

        //    IsBusy = true;
        //    ObservableCollection<GetMDAgentList_MDD_V2Result> _tmpDataSet_AgentLst_FULL = new ObservableCollection<GetMDAgentList_MDD_V2Result>();
        //    if (DataSet_AgentLst_FULL != null) {
        //        if (string.IsNullOrEmpty(AgentListStr))
        //            _tmpDataSet_AgentLst_FULL.Clear();
        //        else {
        //            List<String> _agentList = AgentListStr.Split(',').ToList();
        //            _tmpDataSet_AgentLst_FULL = new ObservableCollection<GetMDAgentList_MDD_V2Result>(DataSet_AgentLst_FULL.Where(p => _agentList.Contains(p.wAgentCodeIn)));
        //        }

        //        DataSetFilter(_tmpDataSet_AgentLst_FULL);
        //    }
        //    IsBusy = false;
        //}
        private void OnShowReasonCommand(object pData) {
            if (string.IsNullOrEmpty(((RollsMary.Base.BaseService.GetMDAgentList_MDD_V2Result)pData).wReasonStr_Org))
                ((RollsMary.Base.BaseService.GetMDAgentList_MDD_V2Result)pData).wReasonStr_Org = ((RollsMary.Base.BaseService.GetMDAgentList_MDD_V2Result)pData).wReasonStr;

            string _wAgentCodeIn = ((RollsMary.Base.BaseService.GetMDAgentList_MDD_V2Result)pData).wAgentCodeIn;
            string _AgentReason = ((RollsMary.Base.BaseService.GetMDAgentList_MDD_V2Result)pData).wReasonStr_Org;
            int _MaxNo = 0;
            string _wReasonStr = "";

            if (!string.IsNullOrEmpty(_AgentReason)) {
                string[] _AgentReasonList = _AgentReason.Split('\n');
                _MaxNo = _AgentReasonList.Count();
                //foreach (var item in _AgentReasonList) {
                //    if (!string.IsNullOrEmpty(item) || !_AgentReason.Contains(item))
                //        _wReasonStr = _wReasonStr == "" ? item.Replace(";", "") : _wReasonStr + Environment.NewLine + item.Replace(";", "");
                //}
                _wReasonStr = _AgentReason;
            }

            if (((RollsMary.Base.BaseService.GetMDAgentList_MDD_V2Result)pData).wReason == "L") {
                if (this.DatingDataLst != null && this.DatingDataLst.Count > 0) {
                    if (this.DatingDataLst.Where(x => x.wGroupAgentList.Contains(_wAgentCodeIn)).Any()) {
                        var _DatingReasonLst = this.DatingDataLst.Where(x => x.wGroupAgentList.Contains(_wAgentCodeIn)).Select(x => x.wFirstGroupName).Distinct().ToList();
                        //var _DatingReasonLst = this.DatingDataLst.Select(x => x.wFirstGroupName).Distinct().ToList();
                        foreach (var item in _DatingReasonLst) {
                            if (!_wReasonStr.Contains(item)) {
                                if (!string.IsNullOrEmpty(item) || !_AgentReason.Contains(item)) {
                                    _MaxNo++;
                                    _wReasonStr = _wReasonStr == "" ? _MaxNo.ToString() + item.Replace(";", "") : _wReasonStr + Environment.NewLine + _MaxNo.ToString() + ". " + item.Replace(";", "");
                                }
                            }
                        }
                    }
                }

                if (this.DinnerDataLst != null && this.DinnerDataLst.Count > 0) {
                    if (this.DinnerDataLst.Where(x => x.wGroupAgentList.Contains(_wAgentCodeIn)).Any()) {
                        var _DinnerReasonLst = this.DinnerDataLst.Where(x => x.wGroupAgentList.Contains(_wAgentCodeIn)).Select(x => x.wFirstGroupName).Distinct().ToList();
                        // var _DinnerReasonLst = this.DinnerDataLst.Select(x => x.wFirstGroupName).Distinct().ToList();
                        foreach (var item in _DinnerReasonLst) {
                            if (!_wReasonStr.Contains(item)) {
                                if (!string.IsNullOrEmpty(item) || !_AgentReason.Contains(item)) {
                                    _MaxNo++;
                                    _wReasonStr = _wReasonStr == "" ? _MaxNo.ToString() + item.Replace(";", "") : _wReasonStr + Environment.NewLine + _MaxNo.ToString() + ". " + item.Replace(";", "");
                                }
                            }
                        }
                    }
                }

            }

            ((RollsMary.Base.BaseService.GetMDAgentList_MDD_V2Result)pData).wReasonStr = _wReasonStr;


        }

        private async void OnShowPhotoCommand(object pData) {

            LoadToolTipsPhoto(pData);
            LoadFollowTeamMember(pData);



        }

        private async void LoadToolTipsPhoto(object pData) {
            var defaultImage = new Image {
                Source = new BitmapImage(
                  new Uri(
                      "pack://application:,,,/RollsMary.Share;Component/Resources/Images/DefaultPhoto.png"))
            };
            string _guid = ((RollsMary.Base.BaseService.GetMDAgentList_MDD_V2Result)pData).wPhotoGuid;

            if (((RollsMary.Base.BaseService.GetMDAgentList_MDD_V2Result)pData).wPhotoImageSizeM == null && !string.IsNullOrEmpty(_guid)) {
                GetDocumentByGuidRp _PhotoRp = await __repository.GetDocumentByGuidAsync(new GetDocumentByGuidRt {
                    pSizeType = 'M',
                    pGuid = _guid

                });
                if (_PhotoRp.wRecordCount > 0) {

                    ((RollsMary.Base.BaseService.GetMDAgentList_MDD_V2Result)pData).wPhotoImageSizeM = LoadImage(_PhotoRp.wLst.FirstOrDefault().wFileData);

                } else {
                    ((RollsMary.Base.BaseService.GetMDAgentList_MDD_V2Result)pData).wPhotoImageSizeM = ((RollsMary.Base.BaseService.GetMDAgentList_MDD_V2Result)pData).wPhotoImage;
                }

            }

        }

        private async void LoadFollowTeamMember(object pData) {

            if (((GetMDAgentList_MDD_V2Result)pData).GetFollowTeamMember_ByAgentCodeInLst == null) {

                GetFollowTeamMember_ByAgentCodeInRp _u = await __repository.GetFollowTeamMember_ByAgentCodeIn(new GetFollowTeamMember_ByAgentCodeInRt {
                    pAgentCodeIn = ((GetMDAgentList_MDD_V2Result)pData).wAgentCodeIn,
                    pDeptCode = "DEVELOP"
                });

                if (_u.wRecordCount > 0) {
                    ((GetMDAgentList_MDD_V2Result)pData).GetFollowTeamMember_ByAgentCodeInLst = new ObservableCollection<GetFollowTeamMember_ByAgentCodeInResult>(_u.wLst.ToList());
                } else {
                    ((GetMDAgentList_MDD_V2Result)pData).GetFollowTeamMember_ByAgentCodeInLst = new ObservableCollection<GetFollowTeamMember_ByAgentCodeInResult>();
                }

            }
        }

        // OP#17308  Feature [市場部系統] 加入約會記錄頁面  Branch:MD-V2 20180326
        private void CreatePopup_ContactTranLstView(string agentCodeIn) {
            CreatePopup("RollsMary.Marketing.dll", "RollsMary.Marketing.View.CRMContactTranLstView", "MEMBERCARD_RTN", new ModelBase() { bAgentCodeIn = agentCodeIn }, true, ActionType.EDIT, true, false);

        }

        private void CreatePopup_AgentAppointDinnerView(GetMDAgentList_MDD_V2Result data = null) {
            if (data != null)
                CreatePopup("RollsMary.Marketing.dll", "RollsMary.Marketing.View.AgentAppointDinnerView", "MEMBERCARD_RTN", new ModelBase() { bData = FirstLoadAgentList, bAgentCodeIn = data.wAgentCodeIn }, true, ActionType.EDIT, true, false);
            else
                CreatePopup("RollsMary.Marketing.dll", "RollsMary.Marketing.View.AgentAppointDinnerView", "MEMBERCARD_RTN", new ModelBase() { bData = FirstLoadAgentList, bAgentCodeIn = null }, true, ActionType.INSERT, true, false);
        }

    }
}
