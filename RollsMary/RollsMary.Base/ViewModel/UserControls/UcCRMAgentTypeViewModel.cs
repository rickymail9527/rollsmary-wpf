using RollsMary.Base.BaseService;
using RollsMary.Base.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcCRMAgentTypeViewModel : ViewModelBase {

        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMAgentTypeViewModel>(TypeKey);
        }

        private BaseRepository __repository = new BaseRepository();
        private decimal __chartValue = ((decimal)340 / 100);
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            //FunctionCd = ViewModelCode.UcCRMCustWLResult;
            ModuleTitle = "Uc CRM Agent Type";
            this.TitleName = Lang.txtAgentType;
        }

        public UcCRMAgentTypeViewModel() {
            //HideColumns = LoginInfo.wLineGrp == "" ? "1,2" : "3,4";
        }

        #region Data Binding
        private string _wAgentCodeIn;

        public string wAgentCodeIn {
            get { return _wAgentCodeIn; }
            set {
                Set(() => wAgentCodeIn, ref _wAgentCodeIn, value);
                Load_AgentTypeData();
            }
        }

        private int __wAgentCount;
        public int wAgentCount {
            get { return __wAgentCount; }
            set {
                Set(() => wAgentCount, ref __wAgentCount, value);
            }
        }

        private decimal __wAgentCountPct = decimal.Zero;
        public decimal wAgentCountPct {
            get { return __wAgentCountPct; }
            set {
                Set(() => wAgentCountPct, ref __wAgentCountPct, value);
            }
        }
        private decimal __wAgentCountPctBar = decimal.Zero;
        public decimal wAgentCountPctBar {
            get { return __wAgentCountPctBar; }
            set {
                Set(() => wAgentCountPctBar, ref __wAgentCountPctBar, value);
            }
        }

        public Visibility wAgentCountPctVis {
            get { return __wAgentCountPct > 0 ? Visibility.Visible : Visibility.Collapsed; }
        }

        private decimal __wAgentCapital;
        public decimal wAgentCapital {
            get { return __wAgentCapital; }
            set {
                Set(() => wAgentCapital, ref __wAgentCapital, value);
            }
        }

        private decimal __wAgentCapitalPct = decimal.Zero;
        public decimal wAgentCapitalPct {
            get { return __wAgentCapitalPct; }
            set {
                Set(() => wAgentCapitalPct, ref __wAgentCapitalPct, value);
            }
        }

        private decimal __wAgentCapitalPctBar = decimal.Zero;
        public decimal wAgentCapitalPctBar {
            get { return __wAgentCapitalPctBar; }
            set {
                Set(() => wAgentCapitalPctBar, ref __wAgentCapitalPctBar, value);
            }
        }

        public Visibility wAgentCapitalPctVis {
            get { return __wAgentCapitalPct > 0 ? Visibility.Visible : Visibility.Collapsed; }
        }

        private int __wGamblersCount;
        public int wGamblersCount {
            get { return __wGamblersCount; }
            set {
                Set(() => wGamblersCount, ref __wGamblersCount, value);
            }
        }

        private decimal __wGamblersCapital;
        public decimal wGamblersCapital {
            get { return __wGamblersCapital; }
            set {
                Set(() => wGamblersCapital, ref __wGamblersCapital, value);
            }
        }

        private decimal __wGamblersCountPct = decimal.Zero;
        public decimal wGamblersCountPct {
            get { return __wGamblersCountPct; }
            set {
                Set(() => wGamblersCountPct, ref __wGamblersCountPct, value);
            }
        }

        private decimal __wGamblersCountPctBar = decimal.Zero;
        public decimal wGamblersCountPctBar {
            get { return __wGamblersCountPctBar; }
            set {
                Set(() => wGamblersCountPctBar, ref __wGamblersCountPctBar, value);
            }
        }

        public Visibility wGamblersCountPctVis {
            get { return __wGamblersCountPct > 0 ? Visibility.Visible : Visibility.Collapsed; }
        }

        private decimal __wGamblersCapitalPct = decimal.Zero;
        public decimal wGamblersCapitalPct {
            get { return __wGamblersCapitalPct; }
            set {
                Set(() => wGamblersCapitalPct, ref __wGamblersCapitalPct, value);
            }
        }
        private decimal __wGamblersCapitalPctBar = decimal.Zero;
        public decimal wGamblersCapitalPctBar {
            get { return __wGamblersCapitalPctBar; }
            set {
                Set(() => wGamblersCapitalPctBar, ref __wGamblersCapitalPctBar, value);
            }
        }

        private decimal __wCountPctBar = 280;
        public decimal wCountPctBar {
            get { return __wCountPctBar; }
            set {
                Set(() => wCountPctBar, ref __wCountPctBar, value);
            }
        }

        private decimal __wCapitalPctBar = 280;
        public decimal wCapitalPctBar {
            get { return __wCapitalPctBar; }
            set {
                Set(() => wCapitalPctBar, ref __wCapitalPctBar, value);
            }
        }

        public Visibility wGamblersCapitalPctVis {
            get { return __wGamblersCapitalPct > 0 ? Visibility.Visible : Visibility.Collapsed; }
        }

        //private ObservableCollection<GetAgentTypeCRMDashResult> __AgentTypeCRMDashList;
        //public ObservableCollection<GetAgentTypeCRMDashResult> AgentTypeCRMDashList {
        //    get { return __AgentTypeCRMDashList; }
        //    set {
        //        if (AgentTypeCRMDashList == value) return;
        //        Set(() => AgentTypeCRMDashList, ref __AgentTypeCRMDashList, value);
        //    }
        //}

        //private GetAgentRollRankResult __AgentRollRankData = new GetAgentRollRankResult();

        //public GetAgentRollRankResult AgentRollRankData {
        //    get {
        //        if (__AgentRollRankData == null)
        //            __AgentRollRankData = new GetAgentRollRankResult();

        //        return __AgentRollRankData;
        //    }
        //    set {
        //        if (AgentRollRankData == value) return;
        //        Set(() => AgentRollRankData, ref __AgentRollRankData, value);
        //    }
        //}
        #endregion

        #region Function
        private async void Load_AgentTypeData() {
            //IsBusy = true;
            //if (!string.IsNullOrEmpty(wAgentCodeIn)) {
            //    GetAgentTypeCRMDashRp _u = await __repository.GetAgentTypeCRMDashAsync(
            //        new GetAgentTypeCRMDashRt() {
            //            pAgentCodeIn = wAgentCodeIn,
            //            pEndYear = LoginInfo.wYearMth.Substring(0, 4),
            //            pEndMonth = LoginInfo.wYearMth.Substring(4, 2),
            //            pNumOfMonth = 3
            //        });

            //    if (_u.wRecordCount > 0) {
            //        AgentTypeCRMDashList = new ObservableCollection<GetAgentTypeCRMDashResult>(_u.wLst);
            //        if (AgentTypeCRMDashList.Where(s => s.wAgentType == "AGENT").Any()) {
            //            wAgentCount = AgentTypeCRMDashList.Where(s => s.wAgentType == "AGENT").FirstOrDefault().wCount ?? 0;
            //            wAgentCapital = AgentTypeCRMDashList.Where(s => s.wAgentType == "AGENT").FirstOrDefault().wCapital ?? 0;
            //        }
            //        if (AgentTypeCRMDashList.Where(s => s.wAgentType == "GAMBLERS").Any()) {
            //            wGamblersCount = AgentTypeCRMDashList.Where(s => s.wAgentType == "GAMBLERS").FirstOrDefault().wCount ?? 0;
            //            wGamblersCapital = AgentTypeCRMDashList.Where(s => s.wAgentType == "GAMBLERS").FirstOrDefault().wCapital ?? 0;
            //        }

            //        wCountPctBar = 100 * __chartValue;
            //        wCapitalPctBar = 100 * __chartValue;
            //        if (wAgentCount + wGamblersCount > 0) {
            //            wAgentCountPct = ((decimal)wAgentCount / (wAgentCount + wGamblersCount)) * 100;
            //            wGamblersCountPct = (100 - wAgentCountPct);
            //            wAgentCountPctBar = (wAgentCountPct * __chartValue);
            //            wGamblersCountPctBar = (wGamblersCountPct * __chartValue);
            //            wCountPctBar = (100 - wGamblersCountPct - wAgentCountPct) * __chartValue;
            //        }
            //        if (wAgentCapital + wGamblersCapital > 0) {
            //            wAgentCapitalPct = ((decimal)wAgentCapital / (wAgentCapital + wGamblersCapital)) * 100;
            //            wGamblersCapitalPct = (100 - wAgentCapitalPct);
            //            wAgentCapitalPctBar = (wAgentCapitalPct * __chartValue);
            //            wGamblersCapitalPctBar = (wGamblersCapitalPct * __chartValue);
            //            wCapitalPctBar = (100 - wGamblersCapitalPct - wAgentCapitalPct) * __chartValue;
            //        }
            //        RaisePropertyChanged("wCapitalPctBar");
            //        RaisePropertyChanged("wCountPctBar");
            //        RaisePropertyChanged("wAgentCountPctVis");
            //        RaisePropertyChanged("wAgentCapitalPctVis");
            //        RaisePropertyChanged("wGamblersCapitalPctVis");
            //        RaisePropertyChanged("wGamblersCountPctVis");
            //    } else {
            //        AgentTypeCRMDashList = null;
            //    }
            //} else {
            //    AgentTypeCRMDashList = null;
            //}
            //IsBusy = false;
        }
        #endregion

    }
}