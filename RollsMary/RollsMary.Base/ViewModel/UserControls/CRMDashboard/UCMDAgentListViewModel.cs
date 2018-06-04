using GalaSoft.MvvmLight.CommandWpf;
using RollsMary.Base.BaseService;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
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

    public class UCMDAgentListViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UCMDAgentListViewModel>(TypeKey);
        }

        private Service.BaseRepository __repository = new Service.BaseRepository();
        private bool isShowDetails = false;
        private static string DetailCol = "11,12,13,14,15,19,20,21,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45";

        public UCMDAgentListViewModel() {

        }
        public RelayCommand<object> PopPageCommand { get; private set; }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCMDAGENTLIST;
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

        private string _Title = Lang.txtMDAgentList;
        public string Title { get { return _Title; } set { Set(() => Title, ref _Title, value); } }

        private string _usrID = "";
        public string UsrID { get { return _usrID; } set { Set(() => UsrID, ref _usrID, value); } }

        private string _sort = "DEFAULT";
        public string Sort { get { return _sort; } set { Set(() => Sort, ref _sort, value); } }

        private Visibility __IsShowDtlColumns = Visibility.Collapsed;
        public Visibility IsShowDtlColumns { get { return __IsShowDtlColumns; } set { Set(() => IsShowDtlColumns, ref __IsShowDtlColumns, value); } }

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

        private RelayCommand<object> __ShowMDBossCommand;

        public RelayCommand<object> ShowMDBossCommand {
            get {
                if (__ShowMDBossCommand == null) {
                    __ShowMDBossCommand = new RelayCommand<object>((param) => OnShowMDBossCommand(param));
                }
                return __ShowMDBossCommand;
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

        private ObservableCollection<GetMDAgentList_MDDResult> __DataSet_AgentLst_FULL;
        public ObservableCollection<GetMDAgentList_MDDResult> DataSet_AgentLst_FULL { get { return __DataSet_AgentLst_FULL; } set { Set(() => DataSet_AgentLst_FULL, ref __DataSet_AgentLst_FULL, value); } }

        private ObservableCollection<GetMDAgentList_MDDResult> __DataSet_AgentLst;
        public ObservableCollection<GetMDAgentList_MDDResult> DataSet_AgentLst { get { return __DataSet_AgentLst; } set { Set(() => DataSet_AgentLst, ref __DataSet_AgentLst, value); } }

        private int __RecordCount = 0;
        public int RecordCount { get { return __RecordCount; } set { Set(() => RecordCount, ref __RecordCount, value); } }

        private string __YearMth;
        public string YearMth { get { return __YearMth; } set { Set(() => YearMth, ref __YearMth, value); } }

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

        private void onSearchAgentLstCommand() {
            UcPagerVM.PageNum = 1;
            LoadAgentLst();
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
                    DataSetFilter();
                    break;
            }
        }

        private async void LoadAgentLst() {
            try {
                this.IsBusy = true;

                GetMDAgentSearchRt _rt = new GetMDAgentSearchRt();
                _rt.pUsrID = UsrID;
                _rt.pSearchXML = SearchPanelVM.GetSearchXML();
                _rt.pYearMth = YearMth;
                _rt.bSort = "|w" + Sort + "|";
                _rt.bPageNum = UcPagerVM.PageNum;
                _rt.bPageSize = UcPagerVM.PageSize;
                _rt.pRole = Role;
                _rt.pTeamRID = TeamRID;
                _rt.pSizeType = 'S';

                GetMDAgentList_MDDRp _rp = await __repository.GetMDAgentList_MDD(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        DataSet_AgentLst_FULL = new ObservableCollection<GetMDAgentList_MDDResult>(_rp.wLst);

                        (from p in DataSet_AgentLst_FULL select p).ToList()
                                        .ForEach(x => x.wPhotoImage = LoadImage(x.wPhoto));


                        UcPagerVM.RecordCount = DataSet_AgentLst_FULL.FirstOrDefault().wCnt ?? 0;

                        DataSetFilter();
                    } else {
                        if (DataSet_AgentLst_FULL != null) {
                            DataSet_AgentLst_FULL.Clear();
                            DataSet_AgentLst.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        UcPagerVM.RecordCount = 0;
                    }

                    LoadDateTime = DateTime.UtcNow.AddHours(8);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }

            } finally {
                this.IsBusy = false;
            }
        }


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

            if (((GetMDAgentList_MDDResult)pData).wMDBossPhotoImage == null) {

                GetMDBossPhoto_ByAgentCodeInRp _u = await __repository.GetMDBossPhoto_ByAgentCodeIn(new GetMDBossPhoto_ByAgentCodeInRt { pAgentCodeIn = ((GetMDAgentList_MDDResult)pData).wAgentCodeIn, pSizeType = 'M' });
                if (_u.wRecordCount > 0) {
                    ((GetMDAgentList_MDDResult)pData).wMDBossPhotoImage = LoadImage(_u.wLst.FirstOrDefault().wFileData);
                } else {

                    ((GetMDAgentList_MDDResult)pData).wMDBossPhotoImage = defaultImage.Source as BitmapImage;
                }
            }
        }

        private void OnSetSortingCommand(object pData) {

            if (pData.ToString() == this.Sort.Replace("_Desc", "")) {
                if (this.Sort.Contains("_Desc"))
                    this.Sort = pData.ToString();
                else
                    this.Sort = pData.ToString() + "_Desc";

            } else {
                this.Sort = pData.ToString();
            }




            DataSetFilter();
        }

        private void OnDialCommand(object pRecord) {
            GetMDAgentList_MDDResult AgentResult = (GetMDAgentList_MDDResult)pRecord;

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
            GetMDAgentList_MDDResult AgentResult = (GetMDAgentList_MDDResult)pRecord;
            // CreatePopup(typeof(PopupAgentContactListView), "", new ModelBase() { bAgentCodeIn = AgentResult.wAgentCodeIn }, true);
            CreatePopup_AgentContact(AgentResult.wAgentCodeIn);
        }

        private void DataSetFilter() {
            if (DataSet_AgentLst_FULL != null) {


                var sortkey = typeof(GetMDAgentList_MDDResult).GetProperty(Sort.Replace("_Desc", ""));

                if (sortkey == null) {
                    sortkey = typeof(GetMDAgentList_MDDResult).GetProperty("wAgentCode_Display");
                }

                if (Sort.Contains("_Desc")) {
                    DataSet_AgentLst = new ObservableCollection<GetMDAgentList_MDDResult>(DataSet_AgentLst_FULL.OrderByDescending(o => sortkey.GetValue(o, null)).Skip((UcPagerVM.PageNum - 1) * UcPagerVM.PageSize).Take(UcPagerVM.PageSize));
                } else {
                    DataSet_AgentLst = new ObservableCollection<GetMDAgentList_MDDResult>(DataSet_AgentLst_FULL.OrderBy(o => sortkey.GetValue(o, null)).Skip((UcPagerVM.PageNum - 1) * UcPagerVM.PageSize).Take(UcPagerVM.PageSize));

                }
            }
        }

        private async void OnShowPhotoCommand(object pData) {


            var defaultImage = new Image {
                Source = new BitmapImage(
                   new Uri(
                       "pack://application:,,,/RollsMary.Share;Component/Resources/Images/DefaultPhoto.png"))
            };
            string _guid = ((RollsMary.Base.BaseService.GetMDAgentList_MDDResult)pData).wPhotoGuid;

            if (((RollsMary.Base.BaseService.GetMDAgentList_MDDResult)pData).wPhotoImageSizeM == null && !string.IsNullOrEmpty(_guid)) {
                GetDocumentByGuidRp _PhotoRp = await __repository.GetDocumentByGuidAsync(new GetDocumentByGuidRt {
                    pSizeType = 'M',
                    pGuid = _guid

                });
                if (_PhotoRp.wRecordCount > 0) {

                    ((RollsMary.Base.BaseService.GetMDAgentList_MDDResult)pData).wPhotoImageSizeM = LoadImage(_PhotoRp.wLst.FirstOrDefault().wFileData);

                }

            } else if (((RollsMary.Base.BaseService.GetMDAgentList_MDDResult)pData).wPhotoImageSizeM == null && string.IsNullOrEmpty(_guid)) {
                ((RollsMary.Base.BaseService.GetMDAgentList_MDDResult)pData).wPhotoImageSizeM = ((RollsMary.Base.BaseService.GetMDAgentList_MDDResult)pData).wPhotoImage;
            }
        }
    }
}