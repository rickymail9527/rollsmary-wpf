using RollsMary.Base.BaseService;
using RollsMary.Base.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcCRMAgentCreditInfoViewModel : ViewModelBase {

        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMAgentCreditInfoViewModel>(TypeKey);
        }

        private BaseRepository __repository = new BaseRepository();
        private decimal __chatValue = (decimal)(600 / 100);
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            //FunctionCd = ViewModelCode.UcCRMCustWLResult;
            ModuleTitle = "Uc CRM CustWL Result";
            TitleName = Lang.txtCRMCreditInfo;
        }

        public UcCRMAgentCreditInfoViewModel() {
            //HideColumns = LoginInfo.wLineGrp == "" ? "1,2" : "3,4";
        }

        #region Data Bindin
        private string __wAgentCodeIn;

        public string wAgentCodeIn {
            get { return __wAgentCodeIn; }
            set {
                Set(() => wAgentCodeIn, ref __wAgentCodeIn, value);
                Load_AgentCredit();
                Load_AgentIOU();
            }
        }

        private decimal __wCreditAmt;

        public decimal wCreditAmt {
            get { return __wCreditAmt; }
            set {
                Set(() => wCreditAmt, ref __wCreditAmt, value);
            }
        }

        private decimal __wAvaibleCreditAmt;
        public decimal wAvaibleCreditAmt {
            get { return (__wCreditAmt - __wOutstanding); }
            set {
                Set(() => wAvaibleCreditAmt, ref __wAvaibleCreditAmt, value);
            }
        }

        private decimal __wOutstanding;

        public decimal wOutstanding {
            get { return __wOutstanding; }
            set {
                Set(() => wOutstanding, ref __wOutstanding, value);
            }
        }

        private decimal __wOverdueOutstanding;
        public decimal wOverdueOutstanding {
            get { return __wOverdueOutstanding; }
            set { Set(() => wOverdueOutstanding, ref __wOverdueOutstanding, value); }
        }

        private decimal __wFreezeAmt;
        public decimal wFreezeAmt {
            get { return __wFreezeAmt; }
            set { Set(() => wFreezeAmt, ref __wFreezeAmt, value); }
        }

        private DateTime __wLastIOUDate;
        public DateTime wLastIOUDate {
            get { return __wLastIOUDate; }
            set { Set(() => wLastIOUDate, ref __wLastIOUDate, value); }
        }

        private string __wLastIOUDateStr;
        public string wLastIOUDateStr {
            get { return __wLastIOUDate == null ? "" : __wLastIOUDate.ToString(ConstantString.STR_DATE); }
        }

        private DateTime __wLastOverdueDate;
        public DateTime wLastOverdueDate {
            get { return __wLastOverdueDate; }
            set { Set(() => wLastOverdueDate, ref __wLastOverdueDate, value); }
        }

        private string __wLastOverdueDateStr;
        public string wLastOverdueDateStr {
            get { return __wLastOverdueDate == null ? "" : wLastOverdueDate.ToString(ConstantString.STR_DATE); }
        }

        private int __wFreezeDay;
        public int wFreezeDay {
            get { return __wFreezeDay; }
            set { Set(() => wFreezeDay, ref __wFreezeDay, value); }
        }

        private decimal __wOverduePercentage;
        public decimal wOverduePercentage {
            get { return __wOverduePercentage; }
            set { Set(() => wOverduePercentage, ref __wOverduePercentage, value); }
        }

        private decimal __wAvgOverdueDay;
        public decimal wAvgOverdueDay {
            get { return __wAvgOverdueDay; }
            set { Set(() => wAvgOverdueDay, ref __wAvgOverdueDay, value); }
        }

        private int __wMaxOverdueDay;
        public int wMaxOverdueDay {
            get { return __wMaxOverdueDay; }
            set { Set(() => wMaxOverdueDay, ref __wMaxOverdueDay, value); }
        }

        #region Bar Chat
        private decimal __wTotalOutstandingPct;
        public decimal wTotalOutstandingPct {
            get { return __wTotalOutstandingPct; }
            set { Set(() => wTotalOutstandingPct, ref __wTotalOutstandingPct, value); }
        }

        private decimal __wTotalOutstandingPctBar;
        public decimal wTotalOutstandingPctBar {
            get { return __wTotalOutstandingPctBar; }
            set { Set(() => wTotalOutstandingPctBar, ref __wTotalOutstandingPctBar, value); }
        }

        //private Visibility __VisTotalOutstandingPct = Visibility.Collapsed;
        public Visibility VisTotalOutstandingPct {
            get { return __wTotalOutstandingPct > 0 ? Visibility.Visible : Visibility.Collapsed; }
        }

        private decimal __wTotalAvaiblePct;
        public decimal wTotalAvaiblePct {
            get { return __wTotalAvaiblePct; }
            set { Set(() => wTotalAvaiblePct, ref __wTotalAvaiblePct, value); }
        }

        private decimal __wTotalAvaiblePctBar;
        public decimal wTotalAvaiblePctBar {
            get { return __wTotalAvaiblePctBar; }
            set { Set(() => wTotalAvaiblePctBar, ref __wTotalAvaiblePctBar, value); }
        }

        //private Visibility __VisTotalAvaiblePct = Visibility.Collapsed;
        public Visibility VisTotalAvaiblePct {
            get { return __wTotalAvaiblePct > 0 ? Visibility.Visible : Visibility.Collapsed; }
        }

        private decimal __wFreezePct;
        public decimal wFreezePct {
            get { return __wFreezePct; }
            set { Set(() => wFreezePct, ref __wFreezePct, value); }
        }

        private decimal __wFreezePctBar;
        public decimal wFreezePctBar {
            get { return __wFreezePctBar; }
            set { Set(() => wFreezePctBar, ref __wFreezePctBar, value); }
        }

        //private Visibility __VisFreezePct = Visibility.Collapsed;
        public Visibility VisFreezePct {
            get { return __wFreezePct > 0 ? Visibility.Visible : Visibility.Collapsed; }
        }

        private decimal __wOverduePct;
        public decimal wOverduePct {
            get { return __wOverduePct; }
            set { Set(() => wOverduePct, ref __wOverduePct, value); }
        }

        private decimal __wOverduePctBar;
        public decimal wOverduePctBar {
            get { return __wOverduePctBar; }
            set { Set(() => wOverduePctBar, ref __wOverduePctBar, value); }
        }

        //private Visibility __VisOverduePct = Visibility.Collapsed;
        public Visibility VisOverduePct {
            get { return __wOverduePct > 0 ? Visibility.Visible : Visibility.Collapsed; }
        }

        private decimal __wOutstandingPct;
        public decimal wOutstandingPct {
            get { return __wOutstandingPct; }
            set { Set(() => wOutstandingPct, ref __wOutstandingPct, value); }
        }

        private decimal __wOutstandingPctBar;
        public decimal wOutstandingPctBar {
            get { return __wOutstandingPctBar; }
            set { Set(() => wOutstandingPctBar, ref __wOutstandingPctBar, value); }
        }

        //private Visibility __VisOutstandingPct = Visibility.Collapsed;
        public Visibility VisOutstandingPct {
            get { return __wOutstandingPct > 0 ? Visibility.Visible : Visibility.Collapsed; }
        }
        #endregion

        //private ObservableCollection<GetAgentCreditResult> __AgentCreditList;
        //public ObservableCollection<GetAgentCreditResult> AgentCreditList {
        //    get { return __AgentCreditList; }
        //    set {
        //        if (AgentCreditList == value) return;
        //        Set(() => AgentCreditList, ref __AgentCreditList, value);
        //    }
        //}

        //private GetAgentCreditResult __AgentCreditData = new GetAgentCreditResult();
        //public GetAgentCreditResult AgentCreditData {
        //    get {
        //        if (__AgentCreditData == null)
        //            __AgentCreditData = new GetAgentCreditResult();

        //        return __AgentCreditData;
        //    }
        //    set {
        //        if (AgentCreditData == value) return;
        //        Set(() => AgentCreditData, ref __AgentCreditData, value);
        //    }
        //}

        //private ObservableCollection<GetAgentIOUResult> __AgentIOUList;
        //public ObservableCollection<GetAgentIOUResult> AgentIOUList {
        //    get { return __AgentIOUList; }
        //    set {
        //        if (AgentIOUList == value) return;
        //        Set(() => AgentIOUList, ref __AgentIOUList, value);
        //    }
        //}

        //private GetAgentIOUResult __AgentIOUData = new GetAgentIOUResult();

        //public GetAgentIOUResult AgentIOUData {
        //    get {
        //        if (__AgentIOUData == null)
        //            __AgentIOUData = new GetAgentIOUResult();

        //        return __AgentIOUData;
        //    }
        //    set {
        //        if (AgentIOUData == value) return;
        //        Set(() => AgentIOUData, ref __AgentIOUData, value);
        //    }
        //}
        #endregion

        #region Function
        private async void Load_AgentCredit() {
            //if (!string.IsNullOrEmpty(wAgentCodeIn)) {
            //    GetAgentCreditRp _u = await __repository.GetAgentCreditAsync(
            //        new GetAgentCreditRt() {
            //            pAgentCodeIn = wAgentCodeIn
            //        });

            //    if (_u.wRecordCount > 0) {
            //        AgentCreditList = new ObservableCollection<GetAgentCreditResult>(_u.wLst);
            //        AgentCreditData = AgentCreditList.FirstOrDefault();
            //        wCreditAmt = ((AgentCreditData.wCapitalAmt ?? 0) + (AgentCreditData.wCashLoanAmt ?? 0) + (AgentCreditData.wCreditAmt ?? 0) + (AgentCreditData.wCreditAmtForeign ?? 0) +
            //                    (AgentCreditData.wCreditAmtYellow ?? 0) + (AgentCreditData.wCreditCapitalAmt ?? 0) + (AgentCreditData.wForeignCapitalAmt ?? 0) + (AgentCreditData.wMasterCasinoCreditAmt ?? 0) +
            //                    (AgentCreditData.wMthInterestAmt ?? 0));
            //        wAvaibleCreditAmt = wCreditAmt - wOutstanding;
            //    } else {
            //        AgentCreditList = null;
            //    }
            //} else {
            //    AgentCreditList = null;
            //}
        }

        private async void Load_AgentIOU() {
            //IsBusy = true;
            //if (!string.IsNullOrEmpty(wAgentCodeIn)) {
            //    GetAgentIOURp _u = await __repository.GetAgentIOUAsync(
            //        new GetAgentIOURt() {
            //            pAgentCodeIn = wAgentCodeIn,
            //            pYearMonth = LoginInfo.wYearMth,
            //            pShowSubLevel = 'Y'
            //        });
            //    if (_u.wRecordCount > 0) {
            //        AgentIOUList = new ObservableCollection<GetAgentIOUResult>(_u.wLst);
            //        //AgentIOUData = AgentIOUList.FirstOrDefault();
            //        wOutstanding = AgentIOUList.Sum(s => s.wOutstanding) ?? 0;
            //        wOverdueOutstanding = (AgentIOUList.Where(q => q.wOverdue == 'Y').Sum(s => s.wOutstanding)) ?? 0;
            //        wAvaibleCreditAmt = wCreditAmt - wOutstanding;
            //        wFreezeAmt = AgentIOUList.Sum(s => s.wFreezeAmt) ?? 0;
            //        wLastIOUDate = (DateTime)AgentIOUList.Max(s => s.wCheckOutDateTime);
            //        wLastOverdueDate = AgentIOUList.Max(s => ((DateTime)s.wCheckOutDateTime).AddDays(s.wCreditDay ?? 0));
            //        RaisePropertyChanged("wLastIOUDateStr");
            //        RaisePropertyChanged("wLastOverdueDateStr");
            //        int _countOutstanding = AgentIOUList.Count();
            //        int _countOverDue = AgentIOUList.Where(s => s.wOverdue == 'Y').Count();
            //        if (_countOutstanding > 0 && _countOverDue > 0)
            //            wOverduePercentage = (decimal)_countOverDue / (decimal)_countOutstanding;
            //        else
            //            wOverduePercentage = 0;

            //        if (_countOverDue > 0)
            //            wAvgOverdueDay = (AgentIOUList.Where(s => s.wOverdue == 'Y').Sum(s => s.wDayOverDue) ?? 0) / _countOverDue;
            //        else
            //            wAvgOverdueDay = 0;

            //        wMaxOverdueDay = AgentIOUList.Max(s => s.wDayOverDue) ?? 0;

            //        CalBarChatPercentage();
            //    } else {
            //        AgentIOUList = null;
            //    }
            //} else {
            //    AgentIOUList = null;
            //}
            //IsBusy = false;
        }

        private void CalBarChatPercentage() {
            //Chat 1
            wTotalOutstandingPct = (wOutstanding / wCreditAmt == 0 ? 1 : wCreditAmt) * 100;
            wTotalOutstandingPctBar = (wTotalOutstandingPct > 100 ? 100 : wTotalOutstandingPct) * __chatValue;
            wTotalAvaiblePct = 100 - wTotalOutstandingPct;
            wTotalAvaiblePctBar = wTotalAvaiblePct * __chatValue;

            //Char 2
            if (wOutstanding > 0) {
                wOverduePct = (wOverdueOutstanding / wOutstanding) * 100;
                wOverduePctBar = wOverduePct * __chatValue;
                wFreezePct = (wFreezeAmt / wOutstanding) * 100;
                wFreezePctBar = wFreezePct * __chatValue;
            }
            wOutstandingPct = 100 - (wOverduePct + wFreezePct);
            wOutstandingPctBar = wOutstandingPct * __chatValue;
            RaisePropertyChanged("VisFreezePct");
            RaisePropertyChanged("VisOverduePct");
            RaisePropertyChanged("VisOutstandingPct");
        }
        #endregion

    }
}