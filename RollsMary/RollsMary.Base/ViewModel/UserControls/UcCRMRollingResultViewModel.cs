using RollsMary.Base.BaseService;
using RollsMary.Base.Service;
using RollsMary.Share.Global;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcCRMRollingResultViewModel : ViewModelBase {

        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMRollingResultViewModel>(TypeKey);
        }

        private BaseRepository __repository = new BaseRepository();
        private decimal __RollProportionChatValue = (decimal)(150 / 100);
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            //FunctionCd = ViewModelCode.UcCRMCustWLResult;
            ModuleTitle = "Uc CRM CustWL Result";
        }

        public UcCRMRollingResultViewModel() {
            //HideColumns = LoginInfo.wLineGrp == "" ? "1,2" : "3,4";
        }

        #region Data Binding
        private List<Share.Models.Option> __NumOfMonthSource = Share.Global.OptionLst.CustWLNumOfMonthLst.Options;
        public List<Share.Models.Option> NumOfMonthSource { get { return __NumOfMonthSource; } set { Set(() => NumOfMonthSource, ref __NumOfMonthSource, value); } }

        private string __wNumOfMonth = "1";

        public string wNumOfMonth {
            get { return __wNumOfMonth; }
            set {
                Set(() => wNumOfMonth, ref __wNumOfMonth, value);
                Load_AgentRollRankData();
                Load_AgentRollingFlowData();
            }
        }

        private string _wAgentCodeIn;

        public string wAgentCodeIn {
            get { return _wAgentCodeIn; }
            set {
                Set(() => wAgentCodeIn, ref _wAgentCodeIn, value);
                Load_AgentRollRankData();
                Load_AgentRollingFlowData();
            }
        }

        private decimal __wRollingAPct = decimal.Zero;
        public decimal wRollingAPct {
            get { return __wRollingAPct; }
            set {
                Set(() => wRollingAPct, ref __wRollingAPct, value);
            }
        }

        private decimal __wRollingAPctBar = decimal.Zero;
        public decimal wRollingAPctBar {
            get { return __wRollingAPctBar; }
            set {
                Set(() => wRollingAPctBar, ref __wRollingAPctBar, value);
            }
        }

        private decimal __wRollingBPct = decimal.Zero;
        public decimal wRollingBPct {
            get { return __wRollingBPct; }
            set {
                Set(() => wRollingBPct, ref __wRollingBPct, value);
            }
        }

        private decimal __wRollingBPctBar = decimal.Zero;
        public decimal wRollingBPctBar {
            get { return __wRollingBPctBar; }
            set {
                Set(() => wRollingBPctBar, ref __wRollingBPctBar, value);
            }
        }

        private decimal __wRollingTelBPct = decimal.Zero;
        public decimal wRollingTelBPct {
            get { return __wRollingTelBPct; }
            set {
                Set(() => wRollingTelBPct, ref __wRollingTelBPct, value);
            }
        }

        private decimal __wRollingTelBPctBar = decimal.Zero;
        public decimal wRollingTelBPctBar {
            get { return __wRollingTelBPctBar; }
            set {
                Set(() => wRollingTelBPctBar, ref __wRollingTelBPctBar, value);
            }
        }

        //private ObservableCollection<GetAgentRollRankResult> __AgentRollRankDataList;
        //public ObservableCollection<GetAgentRollRankResult> AgentRollRankDataList {
        //    get { return __AgentRollRankDataList; }
        //    set {
        //        if (AgentRollRankDataList == value) return;
        //        Set(() => AgentRollRankDataList, ref __AgentRollRankDataList, value);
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

        //private ObservableCollection<GetAgentRollingFlowResult> __AgentRollingFlowList;
        //public ObservableCollection<GetAgentRollingFlowResult> AgentRollingFlowList {
        //    get { return __AgentRollingFlowList; }
        //    set {
        //        if (AgentRollingFlowList == value) return;
        //        Set(() => AgentRollingFlowList, ref __AgentRollingFlowList, value);
        //    }
        //}
        #endregion

        #region Function
        private async void Load_AgentRollRankData() {
            //IsBusy = true;
            //if (!string.IsNullOrEmpty(wAgentCodeIn)) {
            //    GetAgentRollRankRp _u = await __repository.GetAgentRollRankAsync(
            //        new GetAgentRollRankRt() {
            //            pAgentCodeIn = wAgentCodeIn,
            //            pEndYear = LoginInfo.wYearMth.Substring(0, 4),
            //            pEndMonth = LoginInfo.wYearMth.Substring(4, 2),
            //            pNumOfMonth = Convert.ToInt32(wNumOfMonth)
            //        });

            //    if (_u.wRecordCount > 0) {
            //        AgentRollRankDataList = new ObservableCollection<GetAgentRollRankResult>(_u.wLst);
            //        AgentRollRankData = AgentRollRankDataList.FirstOrDefault();
            //        decimal _totalRolling = (AgentRollRankData.wRollingA ?? 0) + (AgentRollRankData.wRollingB ?? 0) + (AgentRollRankData.wRollingTelB ?? 0);
            //        if (_totalRolling > 0) {
            //            wRollingAPct = ((AgentRollRankData.wRollingA ?? 0) / _totalRolling) * 100;
            //            wRollingAPctBar = wRollingAPct * __RollProportionChatValue;
            //            wRollingBPct = ((AgentRollRankData.wRollingB ?? 0) / _totalRolling) * 100;
            //            wRollingBPctBar = wRollingBPct * __RollProportionChatValue;
            //            wRollingTelBPct = ((AgentRollRankData.wRollingTelB ?? 0) / _totalRolling) * 100;
            //            wRollingTelBPctBar = wRollingTelBPct * __RollProportionChatValue;
            //        }
            //    } else {
            //        AgentRollRankDataList = null;
            //    }
            //} else {
            //    AgentRollRankDataList = null;
            //}
            //IsBusy = false;
        }

        private async void Load_AgentRollingFlowData() {
            //if (!string.IsNullOrEmpty(wAgentCodeIn)) {
            //    GetAgentRollingFlowRp _u = await __repository.GetAgentRollingFlowAsync(
            //        new GetAgentRollingFlowRt() {
            //            pAgentCodeIn = wAgentCodeIn,
            //            pEndYear = LoginInfo.wYearMth.Substring(0, 4),
            //            pEndMonth = LoginInfo.wYearMth.Substring(4, 2),
            //            pNumOfMonth = 6
            //        });

            //    if (_u.wRecordCount > 0) {
            //        AgentRollingFlowList = new ObservableCollection<GetAgentRollingFlowResult>(_u.wLst);

            //    } else {
            //        AgentRollRankDataList = null;
            //    }
            //} else {
            //    AgentRollRankDataList = null;
            //}
        }
        #endregion

    }
}