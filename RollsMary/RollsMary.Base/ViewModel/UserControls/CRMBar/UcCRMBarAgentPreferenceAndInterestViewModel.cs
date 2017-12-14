using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Windows.Input;
using System.Windows.Media;

namespace RollsMary.Base.ViewModel.UserControls.CRMBar {
    public class UcCRMBarAgentPreferenceAndInterestViewModel : ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMBarAgentPreferenceAndInterestViewModel>(TypeKey);
        }

        #region private properties

        private Service.BaseRepository __repository = new Service.BaseRepository();
        private AuthorizedModel __Authorized = null;
        public RelayCommand<object> ShowDtl_Command { get; private set; }
        #endregion private properties

        public UcCRMBarAgentPreferenceAndInterestViewModel() {
            ShowDtl_Command = new RelayCommand<object>((param) => Check_Detail(param as string));

            wTitle = Lang.wHabit;
            wTitleImage = "/RollsMary.Share;Component/Resources/images/CRMBarImage/icn-preference@2x.png";
        }

        #region commands
        private ICommand __ShowDetailCommand;
        public ICommand ShowDetailCommand {
            get {
                if (__ShowDetailCommand == null) {
                    __ShowDetailCommand = new RelayCommand<HeaderCatModel>(OnShowDetail);
                }
                return __ShowDetailCommand;
            }
        }

        #endregion commands

        #region getters and setters
        private string __wAgentCodeIn;
        public string wAgentCodeIn {
            get { return __wAgentCodeIn; }
            set {
                Set(() => wAgentCodeIn, ref __wAgentCodeIn, value);
            }
        }

        private string __wTitle;
        public string wTitle {
            get { return __wTitle; }
            set {
                Set(() => wTitle, ref __wTitle, value);
            }
        }

        private string __wTitleImage;
        public string wTitleImage {
            get { return __wTitleImage; }
            set {
                Set(() => wTitleImage, ref __wTitleImage, value);
            }
        }

        private ObservableCollection<SUNCRM_GetAgentPreferenceAndInterestResult> __AgentPreferenceAndInterestResultLst;
        public ObservableCollection<SUNCRM_GetAgentPreferenceAndInterestResult> AgentPreferenceAndInterestResultLst {
            get { return __AgentPreferenceAndInterestResultLst; }
            set { Set(() => AgentPreferenceAndInterestResultLst, ref __AgentPreferenceAndInterestResultLst, value); }
        }

        private List<HeaderCatModel> __HeaderCatList;
        public List<HeaderCatModel> HeaderCatList {
            get { return __HeaderCatList; }
            set {
                Set(() => HeaderCatList, ref __HeaderCatList, value);
            }
        }

        private List<SubCatModel> __SubCatList;
        public List<SubCatModel> SubCatList {
            get { return __SubCatList; }
            set {
                Set(() => SubCatList, ref __SubCatList, value);
            }
        }

        private List<SUNCRM_GetAgentPreferenceAndInterestResult> __DetailLst;
        public List<SUNCRM_GetAgentPreferenceAndInterestResult> DetailLst {
            get { return __DetailLst; }
            set { Set(() => DetailLst, ref __DetailLst, value); }
        }

        private bool __IsShowTab = false;
        public bool IsShowTab { get { return __IsShowTab; } set { Set(() => IsShowTab, ref __IsShowTab, value); } }

        #endregion

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "UCAGENTAUTH";
        }

        public async void GetAgentPreferenceAndInterest(string pAgentCodeIn) {
            if (wAgentCodeIn != pAgentCodeIn)
                wAgentCodeIn = pAgentCodeIn;

            if (IsShowTab) {

                IsBusy = true;
                GetAgentCRMBarByKeyRt _rt = new GetAgentCRMBarByKeyRt() {
                    AgentCodeIn = pAgentCodeIn
                };
                try {
                    GetAgentPreferenceAndInterestRp _rtn = await __repository.GetAgentPreferenceAndInterestAsync(_rt);
                    if (_rtn.wData != null) {
                        ObservableCollection<SUNCRM_GetAgentPreferenceAndInterestResult> __AgentPreferenceAndInterestResultLst = new ObservableCollection<SUNCRM_GetAgentPreferenceAndInterestResult>(_rtn.wData);
                        HeaderCatList = __AgentPreferenceAndInterestResultLst.GroupBy(g => new { g.wCategory, g.wCategoryName }).Select(g => g.FirstOrDefault()).Select(s => new HeaderCatModel() { wCat = s.wCategory, wCatName = s.wCategoryName, wShowDetail = false }).ToList();
                        foreach (HeaderCatModel header in HeaderCatList) {
                            List<SubCatModel> _subCatLst = new List<SubCatModel>();
                            List<SubCatModel> _tmpSubCatLstNotNegative = new List<SubCatModel>();
                            List<SubCatModel> _tmpSubCatLstNegative = new List<SubCatModel>();
                            // _tmpSubCatLst = __AgentPreferenceAndInterestResultLst.Where(w => w.wCategory == header.wCat).GroupBy(g => new { g.wItemType, g.wItemName }).Select(g => g.FirstOrDefault()).Select(s => new SubCatModel() { wSubCat = s.wItemType, wSubCatName = s.wItemName, wCatIsNegative = s.wIsNegative }).ToList();
                            //喜好
                            List<DetailPreferenceModel> _notNegativePreferenceLst = __AgentPreferenceAndInterestResultLst.Where(w => w.wCategory == header.wCat && w.wIsNegative == 'N').Select(s => new DetailPreferenceModel() { wItemCode = s.wItemType, wItemName = s.wItemName, wItemColor = new SolidColorBrush(Colors.Green) }).ToList();
                            if (_notNegativePreferenceLst != null && _notNegativePreferenceLst.Count() > 0) {
                                _tmpSubCatLstNotNegative.Add(new SubCatModel() {
                                    wSubCat = Lang.wSubCat_NotNegative,
                                    wSubCatName = Lang.wSubCat_NotNegative,
                                    wCatIsNegative = 'N',
                                    wItemColor = new SolidColorBrush(Colors.Green),
                                    wSubCatBackground = (SolidColorBrush)(new BrushConverter().ConvertFrom("#FBFBFB")),
                                    wDetailPreferenceLst = _notNegativePreferenceLst
                                });

                            }

                            //不喜好
                            List<DetailPreferenceModel> _negativePreferenceLst = __AgentPreferenceAndInterestResultLst.Where(w => w.wCategory == header.wCat && w.wIsNegative == 'Y').Select(s => new DetailPreferenceModel() { wItemCode = s.wItemType, wItemName = s.wItemName, wItemColor = new SolidColorBrush(Colors.Red) }).ToList();
                            if (_negativePreferenceLst != null && _negativePreferenceLst.Count() > 0) {
                                _tmpSubCatLstNotNegative.Add(new SubCatModel() {
                                    wSubCat = Lang.wSubCat_Negative,
                                    wSubCatName = Lang.wSubCat_Negative,
                                    wCatIsNegative = 'Y',
                                    wItemColor = new SolidColorBrush(Colors.Red),
                                    wSubCatBackground = (SolidColorBrush)(new BrushConverter().ConvertFrom("#FAFAFA")),
                                    wDetailPreferenceLst = _negativePreferenceLst
                                });
                            }

                            _subCatLst.AddRange(_tmpSubCatLstNotNegative);
                            _subCatLst.AddRange(_tmpSubCatLstNegative);

                            /*foreach (SubCatModel _subCat in _tmpSubCatLst) {
                                List<SubCatModel> _tmpDetailLst = new List<SubCatModel>();

                                _subCat.wDetailPreferenceLst = __AgentPreferenceAndInterestResultLst.Where(w => w.wItemType == _subCat.wSubCat).Select(s => new DetailPreferenceModel() { wItemCode = s.wItemType, wItemName = s.wItemName }).ToList();
                                _subCatLst.Add(_subCat);
                                _tmpDetailLst = __AgentPreferenceAndInterestResultLst.Where(w => w.wCategory == header.wCat && w.wItemType == _subCat.wSubCat).OrderBy(o => o.wSeqNo).Select(s => new SubCatModel() { wItemCode = s.wItemType, wItemName = s.wItemName }).ToList();
                                _subCatLst.AddRange(_tmpDetailLst);


                            }
                            */
                            header.wSubCatLst = _subCatLst;
                        };
                    }
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, ex.Message);
                } finally {
                    IsBusy = false;
                }
            }
        }

        private void OnShowDetail(HeaderCatModel pData) {
            pData.wShowDetail = !pData.wShowDetail;
            RaisePropertyChanged("HeaderCatList");
        }
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                default:
                    GalaSoft.MvvmLight.Messaging.Messenger.Default.Send<Model.Messages.AuthorizedMessage>(
                    new Model.Messages.AuthorizedMessage() { pAuthorized = __Authorized });
                    Show_Detail(pFunctionCd);
                    break;
            }
        }

        /// <summary>
        /// CRM Bar CRM曲尺預設資料保密，List有多個，只要填寫一次，所以要更新其他的Authorized
        /// </summary>
        /// <param name="pAuthorized"></param>
        public void UpdateAuthorized(AuthorizedModel pAuthorized) {
            __Authorized = pAuthorized;
        }
        #endregion public functions

        #region private functions

        private void Check_Detail(string DetailTitle) {
            switch (DetailTitle) {
                // 
                case "SHOWTAB":
                    AuthorizedModel _Authorized = __Authorized;
                    string _crmBarFunctionCd = "CRMBAR_PREFERENCE";
                    Check_ActionCodeProcess("VIEW", null, _crmBarFunctionCd, _Authorized);
                    break;
                default:
                    Show_Detail(DetailTitle);
                    break;
            }
        }
        private void Show_Detail(string DetailTitle) {


            switch (DetailTitle) {
                // 個人資料
                case "SHOWTAB":
                case "CRMBAR_PREFERENCE":
                    IsShowTab = !IsShowTab;
                    if (IsShowTab) {
                        GetAgentPreferenceAndInterest(wAgentCodeIn);
                    }
                    break;
            }
        }

        public class HeaderCatModel : INotifyPropertyChanged {
            public string wCat { get; set; }
            public string wCatName { get; set; }

            private bool _wShowDetail = true;
            public bool wShowDetail {
                get { return _wShowDetail; }
                set {
                    _wShowDetail = value;
                    OnPropertyChanged("wShowDetail");
                }
            }

            public string wArrowImage {
                get {
                    string _source = "";
                    if (wShowDetail)
                        _source = "/RollsMary.Share;Component/Resources/images/CRMBarImage/icn-up-arrow-blue.png";
                    else
                        _source = "/RollsMary.Share;Component/Resources/images/CRMBarImage/icn-down-arrow-blue.png";
                    return _source;
                }
                set { wArrowImage = value; }
            }

            public List<SubCatModel> wSubCatLst { get; set; }

            #region Events

            public event PropertyChangedEventHandler PropertyChanged;

            public event EventHandler SelectionChanged;

            #endregion Events
            #region Event invokers

            private void OnPropertyChanged(string propertyName) {
                PropertyChangedEventHandler changed = PropertyChanged;
                if (changed != null) changed(this, new PropertyChangedEventArgs(propertyName));
            }

            private void OnSelectionChanged() {
                EventHandler changed = SelectionChanged;
                if (changed != null) changed(this, EventArgs.Empty);
            }

            #endregion Event invokers
        }

        public class SubCatModel {
            public string wSubCat { get; set; }
            public string wSubCatName { get; set; }
            public char wCatIsNegative { get; set; }

            public string wTypeImage {
                get {
                    string _source = "";
                    if (!string.IsNullOrEmpty(wSubCat)) {
                        if (wCatIsNegative == 'N')
                            _source = "/RollsMary.Share;Component/Resources/images/CRMBarImage/icn-tick-green@2x.png";
                        else
                            _source = "/RollsMary.Share;Component/Resources/images/CRMBarImage/icn-cross-red@2x.png";
                    }
                    return _source;
                }
                set { wTypeImage = value; }
            }

            public string wItemImage {
                get {
                    string _source = "";
                    if (!string.IsNullOrEmpty(wItemCode)) {
                        _source = "/RollsMary.Share;Component/Resources/images/CRMBarImage/player-month-active.png";
                    }
                    return _source;
                }
                set { wItemImage = value; }
            }
            private SolidColorBrush _wSubCatBackground = new SolidColorBrush(Colors.White);
            public SolidColorBrush wSubCatBackground {
                get { return _wSubCatBackground; }
                set { _wSubCatBackground = value; }
            }
            public string wItemCode { get; set; }
            public string wItemName { get; set; }
            public List<DetailPreferenceModel> wDetailPreferenceLst { get; set; }
            public SolidColorBrush wItemColor { get; set; }
        }

        public class DetailPreferenceModel {
            public string wItemCode { get; set; }
            public string wItemName { get; set; }
            public string wItemImage {
                get {
                    string _source = "";
                    if (!string.IsNullOrEmpty(wItemCode)) {
                        _source = "/RollsMary.Share;Component/Resources/images/CRMBarImage/player-month-active.png";
                    }
                    return _source;
                }
                set { wItemImage = value; }
            }
            public SolidColorBrush wItemColor { get; set; }
        }
        #endregion private functions
    }
}
