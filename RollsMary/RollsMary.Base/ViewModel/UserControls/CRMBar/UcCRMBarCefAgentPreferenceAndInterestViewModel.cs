using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Forms.Integration;
using RollsMary.Base.Helpers;
using CefSharp;
using System.Windows.Controls;
using RollsMary.Base.SystemClass;
using RollsMary.Base.Helper;
using RollsMary.Base.View.PopUp;
using System.Windows;

namespace RollsMary.Base.ViewModel.UserControls.CRMBar
{
    public class UcCRMBarCefAgentPreferenceAndInterestViewModel : ViewModelBase
    {

        public override void Cleanup()
        {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMBarCefAgentPreferenceAndInterestViewModel>(TypeKey);
        }

        #region private properties

        private Service.BaseRepository __repository = new Service.BaseRepository();
        private AuthorizedModel __Authorized = null;
        public RelayCommand<object> ShowDtl_Command { get; private set; }

        private string __sunerp_url_item_code = "SUNERP_CLIENT_URL";
        private string __function_url = "CRMBar/PreferenceProfile";

        #endregion private properties

        public UcCRMBarCefAgentPreferenceAndInterestViewModel()
        {
            ShowDtl_Command = new RelayCommand<object>((param) => Check_Detail(param as string));

            wTitle = Lang.wHabitV2;
            wTitleImage = "/RollsMary.Share;Component/Resources/images/CRMBarImage/icn-preference@2x.png";
        }

        #region commands
        private ICommand __ShowDetailCommand;
        public ICommand ShowDetailCommand
        {
            get
            {
                if (__ShowDetailCommand == null)
                {
                    __ShowDetailCommand = new RelayCommand<HeaderCatModel>(OnShowDetail);
                }
                return __ShowDetailCommand;
            }
        }

        #endregion commands

        #region getters and setters

        public DockPanel dockpanel = new DockPanel();
        private int __webHeight;
        public int webHeight
        {
            get { return __webHeight; }
            set { Set(() => webHeight, ref __webHeight, value); }
        }

        private ICommand _AddPreferenceCommand;
        public ICommand AddPreferenceCommand
        {
            get
            {
                if (_AddPreferenceCommand == null)
                {
                    _AddPreferenceCommand = new RelayCommand<object>((param) => OnAddPreferenceCommand());
                }
                return _AddPreferenceCommand;
            }
        }

        private string __wAgentCodeIn;
        public string wAgentCodeIn
        {
            get { return __wAgentCodeIn; }
            set
            {
                Set(() => wAgentCodeIn, ref __wAgentCodeIn, value);
            }
        }

        private string __wTitle;
        public string wTitle
        {
            get { return __wTitle; }
            set
            {
                Set(() => wTitle, ref __wTitle, value);
            }
        }

        private string __wTitleImage;
        public string wTitleImage
        {
            get { return __wTitleImage; }
            set
            {
                Set(() => wTitleImage, ref __wTitleImage, value);
            }
        }

        private PreferenceProfileModel __selectedPreferenceProfile;
        public PreferenceProfileModel selectedPreferenceProfile
        {
            get { return __selectedPreferenceProfile; }
            set
            {
                Set(() => selectedPreferenceProfile, ref __selectedPreferenceProfile, value);
            }
        }

        private ObservableCollection<SUNCRM_GetAgentPreferenceAndInterestResult> __AgentPreferenceAndInterestResultLst;
        public ObservableCollection<SUNCRM_GetAgentPreferenceAndInterestResult> AgentPreferenceAndInterestResultLst
        {
            get { return __AgentPreferenceAndInterestResultLst; }
            set { Set(() => AgentPreferenceAndInterestResultLst, ref __AgentPreferenceAndInterestResultLst, value); }
        }

        private List<HeaderCatModel> __HeaderCatList;
        public List<HeaderCatModel> HeaderCatList
        {
            get { return __HeaderCatList; }
            set
            {
                Set(() => HeaderCatList, ref __HeaderCatList, value);
            }
        }

        private List<SUNCRM_GetAgentPreferenceAndInterestResult> __DetailLst;
        public List<SUNCRM_GetAgentPreferenceAndInterestResult> DetailLst
        {
            get { return __DetailLst; }
            set { Set(() => DetailLst, ref __DetailLst, value); }
        }

        private List<SUNCRM_GetAgentPreferenceAndInterestV2_MasterResult> __AgentPreferenceAndInterestV2_MasterLst;
        public List<SUNCRM_GetAgentPreferenceAndInterestV2_MasterResult> AgentPreferenceAndInterestV2_MasterLst
        {
            get { return __AgentPreferenceAndInterestV2_MasterLst; }
            set { Set(() => AgentPreferenceAndInterestV2_MasterLst, ref __AgentPreferenceAndInterestV2_MasterLst, value); }
        }

        private List<SUNCRM_GetAgentPreferenceAndInterestV2_DetailsResult> __AgentPreferenceAndInterestV2_DetailsLst;
        public List<SUNCRM_GetAgentPreferenceAndInterestV2_DetailsResult> AgentPreferenceAndInterestV2_DetailsLst
        {
            get { return __AgentPreferenceAndInterestV2_DetailsLst; }
            set { Set(() => AgentPreferenceAndInterestV2_DetailsLst, ref __AgentPreferenceAndInterestV2_DetailsLst, value); }
        }

        private bool __IsShowTab = false;
        public bool IsShowTab { get { return __IsShowTab; } set { Set(() => IsShowTab, ref __IsShowTab, value); } }

        #endregion

        #region public functions
        public async override void Set_ViewModel()
        {
            //Set ViewModel Setting
            FunctionCd = "CRM_RIGHT_BAR";
            await GetAgentPreferenceMasterAsync();
        }

        public async void GetAgentPreferenceAndInterest(string pAgentCodeIn)
        {
            List<HeaderCatModel> _headerList;
            if (wAgentCodeIn != pAgentCodeIn)
            {
                wAgentCodeIn = pAgentCodeIn;
                SendAgentCodeInToReact(pAgentCodeIn);
            }

            if (IsShowTab)
            {

                IsBusy = true;
                try
                {
                    _headerList = new List<HeaderCatModel>();
                    DetailLst = new List<SUNCRM_GetAgentPreferenceAndInterestResult>();

                    await GetAgentPreferenceDetailsAsync(pAgentCodeIn);

                    AgentPreferenceAndInterestV2_MasterLst.Where(s => string.IsNullOrEmpty(s.wParentCd)).ToList().ForEach(s => {
                        _headerList.Add(new HeaderCatModel()
                        {
                            wCat = s.wPreferenceCd,
                            wCatName = s.wCName,
                            wShowDetail = false,
                            wItemColor = UCCRMBarAgentPreferenceColorOptLst.OptionsColor[_headerList.Count()].Color
                        });
                    });

                    if (_headerList != null && _headerList.Count() > 0)
                    {
                        _headerList.ForEach(s => s.wSubCatLst = LoadRecursion(s.wCat));
                    }
                    HeaderCatList = _headerList;
                }
                catch (Exception ex)
                {
                    ShowMessage(DialogType.Error, ex.Message);
                }
                finally
                {
                    IsBusy = false;
                }
            }
        }

        private async Task GetAgentPreferenceMasterAsync()
        {
            try
            {
                GetAgentPreferenceAndInterestV2_MasterRp _rtn = await __repository.GetAgentPreferenceAndInterestV2_MasterAsync();
                if (_rtn.msg == "OK")
                {
                    if (_rtn.wData != null)
                    {
                        AgentPreferenceAndInterestV2_MasterLst = new List<SUNCRM_GetAgentPreferenceAndInterestV2_MasterResult>(_rtn.wData);
                    }
                }
            }
            catch (Exception _ex)
            {
                ShowMessage(DialogType.Error, _ex.Message);
            }
        }

        private async Task GetAgentPreferenceDetailsAsync(string pAgentCodeIn)
        {
            try
            {
                GetAgentPreferenceAndInterestV2_DetailsRp _rtn = await __repository.GetAgentPreferenceAndInterestV2_DetailsAsync(new GetAgentCRMBarByKeyRt()
                {
                    AgentCodeIn = pAgentCodeIn
                });

                if (_rtn.msg == "OK")
                {
                    if (_rtn.wData != null)
                    {
                        AgentPreferenceAndInterestV2_DetailsLst = new List<SUNCRM_GetAgentPreferenceAndInterestV2_DetailsResult>(_rtn.wData);
                    }
                }
            }
            catch (Exception _ex)
            {
                ShowMessage(DialogType.Error, _ex.Message);
            }
        }

        private List<DetailPreferenceModel> LoadRecursion(string pPreferenceCd)
        {
            List<DetailPreferenceModel> _pItemList = new List<DetailPreferenceModel>();
            try
            {
                foreach (SUNCRM_GetAgentPreferenceAndInterestV2_MasterResult _item in AgentPreferenceAndInterestV2_MasterLst.Where(s => s.wParentCd == pPreferenceCd).OrderBy(s => s.wParentCd).ToList())
                {
                    DetailPreferenceModel _detailItem;
                    SUNCRM_GetAgentPreferenceAndInterestV2_DetailsResult _detailInfo = AgentPreferenceAndInterestV2_DetailsLst.Where(s => s.wPreferenceCd == _item.wPreferenceCd).FirstOrDefault();
                    _detailItem = new DetailPreferenceModel() { wDetailPreferenceLst = new List<DetailPreferenceModel>() };

                    if (AgentPreferenceAndInterestV2_MasterLst.Any(s => s.wParentCd == _item.wPreferenceCd))
                    {
                        _detailItem = new DetailPreferenceModel()
                        {
                            wItemCode = _item.wPreferenceCd,
                            wItemName = _item.wCName,
                            wIsNegative = _item.wIsNegative,
                            wIsCategory = true
                        };
                        _detailItem.wDetailPreferenceLst = LoadRecursion(_item.wPreferenceCd);
                        if (_detailItem.wDetailPreferenceLst != null && _detailItem.wDetailPreferenceLst.Count > 0)
                            _pItemList.Add(_detailItem);
                    }
                    else if (AgentPreferenceAndInterestV2_DetailsLst.Any(s => s.wPreferenceCd == _item.wPreferenceCd))
                    {
                        if (_item.wIsOthers == 'N')
                            _detailItem = new DetailPreferenceModel()
                            {
                                wItemCode = _item.wPreferenceCd,
                                wItemName = _item.wCName,
                                wIsNegative = _item.wIsNegative,
                                wIsCategory = false,
                                wDetailPreferenceLst = new List<DetailPreferenceModel>()
                            };
                        else
                            _detailItem = new DetailPreferenceModel()
                            {
                                wItemCode = _item.wPreferenceCd,
                                wItemName = _detailInfo.wValue,
                                wIsNegative = _item.wIsNegative,
                                wIsCategory = false,
                                wDetailPreferenceLst = new List<DetailPreferenceModel>()
                            };
                        _pItemList.Add(_detailItem);
                    }
                }

            }
            catch (Exception _ex)
            {
                ShowMessage(DialogType.Error, _ex.Message);
            }

            return _pItemList;
        }

        private void OnShowDetail(HeaderCatModel pData)
        {
            pData.wShowDetail = !pData.wShowDetail;
            RaisePropertyChanged("HeaderCatList");
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam)
        {
            switch (pFunctionCd)
            {
                default:
                    __Authorized = Authorized;
                    GalaSoft.MvvmLight.Messaging.Messenger.Default.Send<Model.Messages.AuthorizedMessage>(
                    new Model.Messages.AuthorizedMessage() { pAuthorized = __Authorized });
                    Show_Detail(pFunctionCd);
                    break;
            }
        }

        private CefSharp.WinForms.ChromiumWebBrowser _winFormsBrowser;
        public CefSharp.WinForms.ChromiumWebBrowser WinFormsBrowser
        {
            get
            {
                return _winFormsBrowser;
            }
        }

        public WindowsFormsHost MyWindowsFormsHost
        {
            get
            {
                var sysMode = Share.Global.SysInfo.mSysTable.Where(w => w.wItemCode == (__sunerp_url_item_code) && w.wType == "SYS").FirstOrDefault();
                if (sysMode == null || string.IsNullOrWhiteSpace(sysMode.wValue))
                {
                    // ShowMessage(DialogType.Warning, Lang.msgNotSetClientURL);
                    return null;
                }
                if (_winFormsBrowser == null)
                {
                    _winFormsBrowser = new CefSharp.WinForms.ChromiumWebBrowser(sysMode.wValue + (sysMode.wValue.EndsWith("/") ? "" : "/") + __function_url);
                    //_winFormsBrowser = new CefSharp.WinForms.ChromiumWebBrowser("http://localhost:3000/CRMBar" + __function_url);
                    _winFormsBrowser.JavascriptObjectRepository.Register("MaryVM", new MaryToReactFunction(this), true);
                    _winFormsBrowser.MenuHandler = new MenuHandler();
                    // _winFormsBrowser.DownloadHandler = new DownloadHandler();
                }
                return new WindowsFormsHostEx() { Child = _winFormsBrowser };
            }
        }

        public void SendAgentCodeInToReact(string agentCodeIn)
        {
            if (WinFormsBrowser != null)
            {
                WinFormsBrowser.FrameLoadEnd += (sender, args) =>
                {
                    if (args.Frame.IsMain)
                    {
                        _winFormsBrowser.ExecuteScriptAsync($"setCRMBarAgentCodeIn('{SerializeAgentCodeIn.ToJson(agentCodeIn)}')");
                    }
                };
            }

        }


        /// <summary>
        /// CRM Bar CRM曲尺預設資料保密，List有多個，只要填寫一次，所以要更新其他的Authorized
        /// </summary>
        /// <param name="pAuthorized"></param>
        public void UpdateAuthorized(AuthorizedModel pAuthorized)
        {
            __Authorized = pAuthorized;
        }
        #endregion public functions

        #region private functions

        private void OnAddPreferenceCommand()
        {
            if (selectedPreferenceProfile is null ||
                String.IsNullOrEmpty(selectedPreferenceProfile.RefRID) ||
                String.IsNullOrEmpty(selectedPreferenceProfile.RefTable))
            {
                ShowMessage(DialogType.Error, Lang.global_msgNotSpecifiyCust);
            }
            else
            {
                CreatePopup(typeof(PopupCRMPreferenceProfileNewSettingView), "PopupCRMPreferenceProfileNewSettingView", new ModelBase() { bData = selectedPreferenceProfile });
            }

        }

        private void Check_Detail(string DetailTitle)
        {
            switch (DetailTitle)
            {
                // 
                case "SHOWTAB":
                    AuthorizedModel _Authorized = __Authorized;
                    string _crmBarFunctionCd = "CRMBAR_SUNERP_PREFERENCEPROFILE";
                    Check_ActionCodeProcess("VIEW", null, _crmBarFunctionCd, _Authorized);
                    break;
                default:
                    Show_Detail(DetailTitle);
                    break;
            }
        }
        private void Show_Detail(string DetailTitle)
        {


            switch (DetailTitle)
            {
                // 個人資料
                case "SHOWTAB":
                case "CRMBAR_SUNERP_PREFERENCEPROFILE":
                    IsShowTab = !IsShowTab;
                    if (IsShowTab)
                    {
                        GetAgentPreferenceAndInterest(wAgentCodeIn);
                    }
                    break;
            }
        }

        public class HeaderCatModel : INotifyPropertyChanged
        {
            public string wCat { get; set; }
            public string wCatName { get; set; }

            private bool _wShowDetail = true;
            public bool wShowDetail
            {
                get { return _wShowDetail; }
                set
                {
                    _wShowDetail = value;
                    OnPropertyChanged("wShowDetail");
                }
            }

            public string wArrowImage
            {
                get
                {
                    string _source = "";
                    if (wShowDetail)
                        _source = "/RollsMary.Share;Component/Resources/images/CRMBarImage/icn-up-arrow-blue.png";
                    else
                        _source = "/RollsMary.Share;Component/Resources/images/CRMBarImage/icn-down-arrow-blue.png";
                    return _source;
                }
                set { wArrowImage = value; }
            }

            public List<DetailPreferenceModel> wSubCatLst { get; set; }

            public SolidColorBrush wItemColor { get; set; }

            #region Events

            public event PropertyChangedEventHandler PropertyChanged;

            public event EventHandler SelectionChanged;

            #endregion Events
            #region Event invokers

            private void OnPropertyChanged(string propertyName)
            {
                PropertyChangedEventHandler changed = PropertyChanged;
                if (changed != null) changed(this, new PropertyChangedEventArgs(propertyName));
            }

            private void OnSelectionChanged()
            {
                EventHandler changed = SelectionChanged;
                if (changed != null) changed(this, EventArgs.Empty);
            }

            #endregion Event invokers
        }

        public class DetailPreferenceModel
        {
            public string wItemCode { get; set; }
            public string wItemName { get; set; }
            public char wIsNegative { get; set; }
            public bool wIsCategory { get; set; }

            public string wImage
            {
                get
                {
                    string _source = "";
                    if (!string.IsNullOrEmpty(wItemCode))
                    {
                        if (!wIsCategory)
                            _source = "/RollsMary.Share;Component/Resources/images/CRMBarImage/player-month-active.png";
                        else
                        {
                            if (wIsNegative == 'N')
                                _source = "/RollsMary.Share;Component/Resources/images/CRMBarImage/icn-tick-green@2x.png";
                            else
                                _source = "/RollsMary.Share;Component/Resources/images/CRMBarImage/icn-cross-red@2x.png";
                        }
                    }
                    return _source;
                }
                set { wImage = value; }
            }

            public SolidColorBrush wItemColor { get; set; }
            private SolidColorBrush _wBackground = new SolidColorBrush(Colors.White);
            public SolidColorBrush wBackground
            {
                get { return _wBackground; }
                set { _wBackground = value; }
            }
            public List<DetailPreferenceModel> wDetailPreferenceLst { get; set; }
        }
    }
    #endregion private functions
}
