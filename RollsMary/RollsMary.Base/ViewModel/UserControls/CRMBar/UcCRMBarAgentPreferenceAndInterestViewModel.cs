using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.UserControls.CRMBar {
    public class UcCRMBarAgentPreferenceAndInterestViewModel : ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMBarAgentPreferenceAndInterestViewModel>(TypeKey);
        }

        #region private properties

        private Service.BaseRepository __repository = new Service.BaseRepository();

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
            GetAgentCRMBarByKeyRt _rt = new GetAgentCRMBarByKeyRt() {
                AgentCodeIn = pAgentCodeIn
            };
            try {
                GetAgentPreferenceAndInterestRp _rtn = await __repository.GetAgentPreferenceAndInterestAsync(_rt);
                if (_rtn.wData != null) {
                    ObservableCollection<SUNCRM_GetAgentPreferenceAndInterestResult> __AgentPreferenceAndInterestResultLst = new ObservableCollection<SUNCRM_GetAgentPreferenceAndInterestResult>(_rtn.wData);
                    HeaderCatList = __AgentPreferenceAndInterestResultLst.GroupBy(g => new { g.wCat, g.wCatName }).Select(g => g.FirstOrDefault()).Select(s => new HeaderCatModel() { wCat = s.wCat, wCatName = s.wCatName, wShowDetail = false }).ToList();
                    foreach (HeaderCatModel header in HeaderCatList) {
                        List<SubCatModel> _subCatLst = new List<SubCatModel>();
                        List<SubCatModel> _tmpSubCatLst = new List<SubCatModel>();
                        _tmpSubCatLst = __AgentPreferenceAndInterestResultLst.Where(w => w.wCat == header.wCat).GroupBy(g => new { g.wSubCat, g.wSubCatName }).Select(g => g.FirstOrDefault()).Select(s => new SubCatModel() { wSubCat = s.wSubCat, wSubCatName = s.wSubCatName, wCatIsNegative = s.wCatIsNegative ?? 'N' }).ToList();
                        foreach (SubCatModel _subCat in _tmpSubCatLst) {
                            List<SubCatModel> _tmpDetailLst = new List<SubCatModel>();
                            _subCat.wDetailPreferenceLst = __AgentPreferenceAndInterestResultLst.Where(w => w.wSubCat == _subCat.wSubCat).Select(s => new DetailPreferenceModel() { wItemCode = s.wItemCode, wItemName = s.wItemName }).ToList();
                            _subCatLst.Add(_subCat);
                            _tmpDetailLst = __AgentPreferenceAndInterestResultLst.Where(w => w.wCat == header.wCat && w.wSubCat == _subCat.wSubCat).OrderBy(o => o.wSeqNo).Select(s => new SubCatModel() { wItemCode = s.wItemCode, wItemName = s.wItemName }).ToList();
                            _subCatLst.AddRange(_tmpDetailLst);
                        }

                        header.wSubCatLst = _subCatLst;
                    };
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        private void OnShowDetail(HeaderCatModel pData) {
            pData.wShowDetail = !pData.wShowDetail;
            RaisePropertyChanged("HeaderCatList");
        }

        #endregion public functions

        #region private functions
        private void Check_Detail(string DetailTitle) {


            switch (DetailTitle) {
                // 個人資料
                case "SHOWTAB":
                    IsShowTab = !IsShowTab;

                    break;
            }
        }

        public class HeaderCatModel {
            public string wCat { get; set; }
            public string wCatName { get; set; }
            public bool wShowDetail { get; set; }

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

            public string wItemCode { get; set; }
            public string wItemName { get; set; }
            public List<DetailPreferenceModel> wDetailPreferenceLst { get; set; }
        }

        public class DetailPreferenceModel {
            public string wItemCode { get; set; }
            public string wItemName { get; set; }
        }
        #endregion private functions
    }
}
