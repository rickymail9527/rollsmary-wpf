using RollsMary.Base.BaseService;
using RollsMary.Base.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcCRMCustWLResultViewModel : ViewModelBase {

        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMCustWLResultViewModel>(TypeKey);
        }

        private BaseRepository __repository = new BaseRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            //FunctionCd = ViewModelCode.UcCRMCustWLResult;
            ModuleTitle = "Uc CRM CustWL Result";
        }

        public UcCRMCustWLResultViewModel() {
            //HideColumns = LoginInfo.wLineGrp == "" ? "1,2" : "3,4";
        }

        #region Data Binding

        private bool __IsBusy;

        public bool IsBusy {
            get { return __IsBusy; }
            set { Set(() => IsBusy, ref __IsBusy, value); }
        }

        private List<Share.Models.Option> __NumOfMonthSource = Share.Global.OptionLst.CustWLNumOfMonthLst.Options;
        public List<Share.Models.Option> NumOfMonthSource { get { return __NumOfMonthSource; } set { Set(() => NumOfMonthSource, ref __NumOfMonthSource, value); } }

        private string __wNumOfMonth = "1";

        public string wNumOfMonth {
            get { return __wNumOfMonth; }
            set {
                Set(() => wNumOfMonth, ref __wNumOfMonth, value);
                Load_AgentAchievementsData();
            }
        }

        private string _wAgentCodeIn;

        public string wAgentCodeIn {
            get { return _wAgentCodeIn; }
            set {
                Set(() => wAgentCodeIn, ref _wAgentCodeIn, value);
                Load_AgentAchievementsData();
                Load_AgentCustWLSettleInstant();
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

        //private ObservableCollection<GetAgentCustWLSettleInstantResult> __AgentCustWLSettleInstantDataList;
        //public ObservableCollection<GetAgentCustWLSettleInstantResult> AgentCustWLSettleInstantDataList {
        //    get { return __AgentCustWLSettleInstantDataList; }
        //    set {
        //        if (AgentCustWLSettleInstantDataList == value) return;
        //        Set(() => AgentCustWLSettleInstantDataList, ref __AgentCustWLSettleInstantDataList, value);
        //    }
        //}

        //private GetAgentCustWLSettleInstantResult __AgentCustWLSettleInstantData = new GetAgentCustWLSettleInstantResult();

        //public GetAgentCustWLSettleInstantResult AgentCustWLSettleInstantData {
        //    get {
        //        if (__AgentCustWLSettleInstantData == null)
        //            __AgentCustWLSettleInstantData = new GetAgentCustWLSettleInstantResult();

        //        return __AgentCustWLSettleInstantData;
        //    }
        //    set {
        //        if (AgentCustWLSettleInstantData == value) return;
        //        Set(() => AgentCustWLSettleInstantData, ref __AgentCustWLSettleInstantData, value);
        //    }
        //}

        private string __wStayTimeStr;

        public string wStayTimeStr {
            get { return __wStayTimeStr; }
            set {
                Set(() => wStayTimeStr, ref __wStayTimeStr, value);
            }
        }

        private string __wMonthWinLossHeader = LoginInfo.wYearMth.Substring(4, 2) + Lang.wMontly + Lang.global_txtShowAgentSummaryWinLoss;

        public string wMonthWinLossHeader {
            get { return __wMonthWinLossHeader; }
            set {
                Set(() => wMonthWinLossHeader, ref __wMonthWinLossHeader, value);
            }
        }

        private string __wMonthSettleInstant = LoginInfo.wYearMth.Substring(4, 2) + Lang.wMontly + Lang.txtSettleTranInstant;
        public string wMonthSettleInstant {
            get { return __wMonthSettleInstant; }
            set {
                Set(() => wMonthSettleInstant, ref __wMonthSettleInstant, value);
            }
        }
        #endregion

        #region Function
        private async void Load_AgentAchievementsData() {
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
            //        wStayTimeStr = ((int)(AgentRollRankData.wAvgStayTimeInt ?? 0) / (60 * 24)) + "d "
            //            + ((int)((AgentRollRankData.wAvgStayTimeInt ?? 0) % (60 * 24)) / 60) + "h "
            //            + ((int)(AgentRollRankData.wAvgStayTimeInt ?? 0) % 60) + "m";
            //    } else {
            //        AgentRollRankDataList = new ObservableCollection<GetAgentRollRankResult>();
            //    }
            //} else {
            //    AgentRollRankDataList = new ObservableCollection<GetAgentRollRankResult>();
            //}
            //IsBusy = false;
        }

        private async void Load_AgentCustWLSettleInstant() {
            string wYear = LoginInfo.wYearMth.Substring(0, 4);
            string wMonth = LoginInfo.wYearMth.Substring(4, 2);

            //if (!string.IsNullOrEmpty(wAgentCodeIn)) {
            //    GetAgentCustWLSettleInstantRp _u = await __repository.GetAgentCustWLSettleInstantAsync(
            //        new GetAgentCustWLSettleInstantRt() {
            //            pAgentCodeIn = wAgentCodeIn,
            //            pYear = wYear,
            //            pMonth = wMonth
            //        });
            //    if (_u.wRecordCount > 0) {
            //        AgentCustWLSettleInstantDataList = new ObservableCollection<GetAgentCustWLSettleInstantResult>(_u.wLst);
            //        AgentCustWLSettleInstantData = AgentCustWLSettleInstantDataList.FirstOrDefault();
            //    } else {
            //        AgentCustWLSettleInstantDataList = new ObservableCollection<GetAgentCustWLSettleInstantResult>();
            //    }
            //} else {
            //    AgentCustWLSettleInstantDataList = new ObservableCollection<GetAgentCustWLSettleInstantResult>();
            //}
        }
        #endregion

    }
}