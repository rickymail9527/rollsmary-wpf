using RollsMary.Base.BaseService;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading;
using System.Windows;
using System.Windows.Threading;

namespace RollsMary.Base.ViewModel.UserControls.CRMBar {

    public class UcCRMTopBarViewModel : ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMTopBarViewModel>(TypeKey);
        }

        #region private properties
        private string __wAuthCName = "";
        private string __wAgentCodeIn = "";
        private string __wAuthAgentCodeIn = null;

        private string __AgentType = "";

        private Service.BaseRepository __repository = new Service.BaseRepository();
        #endregion private properties

        #region commands



        #endregion commands

        #region getters and setters

        private UcCRMBarAgentProfileViewModel __UcCRMBarAgentProfileVM;
        public UcCRMBarAgentProfileViewModel UcCRMBarAgentProfileVM {
            get {
                if (__UcCRMBarAgentProfileVM == null) {
                    __UcCRMBarAgentProfileVM = new UcCRMBarAgentProfileViewModel();
                }
                return __UcCRMBarAgentProfileVM;
            }
        }

        private UcCRMBarBirthdayViewModel __UcCRMBarBirthdayViewModel;

        public UcCRMBarBirthdayViewModel UcCRMBarBirthdayViewModel {
            get {
                if (__UcCRMBarBirthdayViewModel == null) {
                    __UcCRMBarBirthdayViewModel = new UcCRMBarBirthdayViewModel();
                }
                return __UcCRMBarBirthdayViewModel;
            }
        }

        private UcCRMBarRecentTradeViewModel __UcCRMBRecentTradeViewModel;

        public UcCRMBarRecentTradeViewModel UcCRMBRecentTradeViewModel {
            get {
                if (__UcCRMBRecentTradeViewModel == null) {
                    __UcCRMBRecentTradeViewModel = new UcCRMBarRecentTradeViewModel();
                }
                return __UcCRMBRecentTradeViewModel;
            }
        }

        private UcCRMBarCreateDateViewModel __UcCRMBarCreateDateViewModel;

        public UcCRMBarCreateDateViewModel UcCRMBarCreateDateViewModel {
            get {
                if (__UcCRMBarCreateDateViewModel == null) {
                    __UcCRMBarCreateDateViewModel = new UcCRMBarCreateDateViewModel();
                }
                return __UcCRMBarCreateDateViewModel;
            }
        }

        private UcCRMBarAgentInfoViewModel __UcCRMBarAgentInfoViewModel;

        public UcCRMBarAgentInfoViewModel UcCRMBarAgentInfoViewModel {
            get {
                if (__UcCRMBarAgentInfoViewModel == null) {
                    __UcCRMBarAgentInfoViewModel = new UcCRMBarAgentInfoViewModel();
                }
                return __UcCRMBarAgentInfoViewModel;
            }
        }

        private UcCRMBarAgentTypeViewModel __UcCRMBarAgentTypeViewModel;

        public UcCRMBarAgentTypeViewModel UcCRMBarAgentTypeViewModel {
            get {
                if (__UcCRMBarAgentTypeViewModel == null) {
                    __UcCRMBarAgentTypeViewModel = new UcCRMBarAgentTypeViewModel();
                }
                return __UcCRMBarAgentTypeViewModel;
            }
        }

        private UcCRMBarAgentCreditViewModel __UcCRMBarAgentCreditViewModel;
        public UcCRMBarAgentCreditViewModel UcCRMBarAgentCreditViewModel {
            get {
                if (__UcCRMBarAgentCreditViewModel == null) {
                    __UcCRMBarAgentCreditViewModel = new UcCRMBarAgentCreditViewModel();
                }
                return __UcCRMBarAgentCreditViewModel;
            }
        }

        private UcCRMBarAgentPerformanceViewModel __UcCRMBarAgentPerformanceViewModel;
        public UcCRMBarAgentPerformanceViewModel UcCRMBarAgentPerformanceViewModel {
            get {
                if (__UcCRMBarAgentPerformanceViewModel == null) {
                    __UcCRMBarAgentPerformanceViewModel = new UcCRMBarAgentPerformanceViewModel();
                }
                return __UcCRMBarAgentPerformanceViewModel;
            }
        }

        private UcCRMBarAgentWinLossViewModel __UcCRMBarAgentWinLossViewModel;
        public UcCRMBarAgentWinLossViewModel UcCRMBarAgentWinLossViewModel {
            get {
                if (__UcCRMBarAgentWinLossViewModel == null) {
                    __UcCRMBarAgentWinLossViewModel = new UcCRMBarAgentWinLossViewModel();
                }
                return __UcCRMBarAgentWinLossViewModel;
            }
        }

        private UcCRMBarAgentLastCheckInViewModel __UcCRMBarAgentLastCheckInViewModel;

        public UcCRMBarAgentLastCheckInViewModel UcCRMBarAgentLastCheckInViewModel {
            get {
                if (__UcCRMBarAgentLastCheckInViewModel == null) {
                    __UcCRMBarAgentLastCheckInViewModel = new UcCRMBarAgentLastCheckInViewModel();
                }
                return __UcCRMBarAgentLastCheckInViewModel;
            }
        }

        private UcCRMBarAgentExpensesViewModel __UcCRMBarAgentExpensesViewModel;

        public UcCRMBarAgentExpensesViewModel UcCRMBarAgentExpensesViewModel {
            get {
                if (__UcCRMBarAgentExpensesViewModel == null) {
                    __UcCRMBarAgentExpensesViewModel = new UcCRMBarAgentExpensesViewModel();
                }
                return __UcCRMBarAgentExpensesViewModel;
            }
        }

        private UcCRMBarAgentFollowViewModel __UcCRMBarAgentFollowViewModel;

        public UcCRMBarAgentFollowViewModel UcCRMBarAgentFollowViewModel {
            get {
                if (__UcCRMBarAgentFollowViewModel == null) {
                    __UcCRMBarAgentFollowViewModel = new UcCRMBarAgentFollowViewModel();
                }
                return __UcCRMBarAgentFollowViewModel;
            }
        }

        private UcCRMBarAgentCheckInViewModel __UcCRMBarAgentCheckInViewModel;

        public UcCRMBarAgentCheckInViewModel UcCRMBarAgentCheckInViewModel {
            get {
                if (__UcCRMBarAgentCheckInViewModel == null) {
                    __UcCRMBarAgentCheckInViewModel = new UcCRMBarAgentCheckInViewModel();
                }
                return __UcCRMBarAgentCheckInViewModel;
            }
        }

        private Visibility __isCRMTopBar_Visibility = Visibility.Collapsed;
        public Visibility ShowCRMTopBar {
            get { return __isCRMTopBar_Visibility; }
            set { Set(() => ShowCRMTopBar, ref __isCRMTopBar_Visibility, value); }
        }



        private string __NearRollingMthNum = "6";
        public string NearRollingMthNum {
            get { return __NearRollingMthNum; }
            set {
                Set(() => NearRollingMthNum, ref __NearRollingMthNum, value);
            }
        }
        #endregion

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "UCAGENTAUTH";


        }

        public void LoadAgentCRMBar(string pAgentCodeIn) {

            string _crmBarV2_On = SysInfo.mSysTable.Where(x => x.wItemCode == "IS_CRM_BAR_V2" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "";

            ShowCRMTopBar = _crmBarV2_On == "Y" ? Visibility.Visible : Visibility.Collapsed;

            if (_crmBarV2_On == "N")
                return;

            System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.SystemIdle, (ThreadStart)delegate () { GetAgentProfile(pAgentCodeIn); });
            System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.SystemIdle, (ThreadStart)delegate () { GetAgentFollow(pAgentCodeIn); });
            System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.SystemIdle, (ThreadStart)delegate () { GetAgentType(pAgentCodeIn); });
            System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.SystemIdle, (ThreadStart)delegate () { GetAgentCredit(pAgentCodeIn); });
            System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.SystemIdle, (ThreadStart)delegate () { GetAgentCredit_tags(pAgentCodeIn); });
            System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.SystemIdle, (ThreadStart)delegate () { GetAgentPerformance(pAgentCodeIn); });
            System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.SystemIdle, (ThreadStart)delegate () { GetAgentWinLoss(pAgentCodeIn); });
            System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.SystemIdle, (ThreadStart)delegate () { GetAgentWinLossDtl(pAgentCodeIn); });
            System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.SystemIdle, (ThreadStart)delegate () { GetAgentLastActivity(pAgentCodeIn); });
            System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.SystemIdle, (ThreadStart)delegate () { GetAgentExpense(pAgentCodeIn); });
            System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.SystemIdle, (ThreadStart)delegate () { GetAgentCheckIn(pAgentCodeIn); });
            System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.SystemIdle, (ThreadStart)delegate () { GetAgentCheckIn_Tags(pAgentCodeIn); });



        }


        public async void GetAgentProfile(string pAgentCodeIn) {
            GetAgentCRMBarByKeyRt _rt = new GetAgentCRMBarByKeyRt() {
                AgentCodeIn = pAgentCodeIn
            };
            try {
                GetAgentProfileRp _rtn = await __repository.GetAgentProfileAsync(_rt);

                if (_rtn.wData != null) {
                    long RefRID = Convert.ToInt64(pAgentCodeIn);
                    __AgentType = _rtn.wData.wAgentTypeAP;
                    //AgentInfo
                    UcCRMBarAgentInfoViewModel.UcAgentPhotoVM.wRefRID = RefRID;
                    UcCRMBarAgentInfoViewModel.UcAgentIDVM.wRefRID = RefRID;
                    UcCRMBarAgentInfoViewModel.UcAgentPassportVM.wRefRID = RefRID;
                    UcCRMBarAgentInfoViewModel.UcAgentApplicationVM.wRefRID = RefRID;
                    UcCRMBarAgentInfoViewModel.UcAgentSignatureVM.wRefRID = RefRID;
                    UcCRMBarAgentInfoViewModel.UcPhotoVM = UcCRMBarAgentInfoViewModel.UcAgentIDVM;
                    UcCRMBarAgentInfoViewModel.wLang1 = _rtn.wData.wLang1;
                    UcCRMBarAgentInfoViewModel.wNationality = _rtn.wData.wNationality;
                    //AgentProfile
                    _rtn.wData.wAgentColor = AgentIdentityDtlLst.Options.Where(x => x.Key.Equals(_rtn.wData.wAgent_identity_dtl)).FirstOrDefault().wDescr;
                    UcCRMBarAgentProfileVM.AgentProfile = _rtn.wData;
                    //AgentBirth
                    UcCRMBarBirthdayViewModel.AgentBirth = _rtn.wData;
                    //AgentCreateDate
                    DateTime zeroTime = new DateTime(1, 1, 1);
                    DateTime wCreateDate = _rtn.wData.wCreateDate;
                    TimeSpan wDayDiff = DateTime.UtcNow.AddHours(8).Subtract(wCreateDate); // May as well use midnight's
                    var totalDays = wDayDiff.TotalDays;
                    int wDiffYear = (zeroTime + wDayDiff).Year - 1;
                    int wDiffMonth = (zeroTime + wDayDiff).Month - 1;
                    int wDiffDay = (zeroTime + wDayDiff).Day;
                    string wCreateDateDiffStr = "(";
                    if (wDiffYear > 0)
                        wCreateDateDiffStr += wDiffYear + Lang.wYear;
                    if (wDiffMonth > 0)
                        wCreateDateDiffStr += wDiffMonth + Lang.wMonth;
                    if (wDiffDay > 0)
                        wCreateDateDiffStr += wDiffDay + Lang.wDay;

                    wCreateDateDiffStr += ")";


                    UcCRMBarCreateDateViewModel.wCreateDateStr = _rtn.wData.wCreateDate.ToString(ConstantString.STR_DATE) + wCreateDateDiffStr;
                    UcCRMBarCreateDateViewModel.wIsNewRegistered = _rtn.wData.wIsNewRegistered == "Y" ? Visibility.Visible : Visibility.Collapsed;
                    if (_rtn.wData.wAgentTypeAP != string.Empty) {
                        UcCRMBarCreateDateViewModel.AgentTypeVis = Visibility.Visible;
                        UcCRMBarCreateDateViewModel.AgentTypeBackColor =
                                _rtn.wData.wAgentTypeAP == "GAMBLERS" ? "#f27dac" : "#61d36e";
                        UcCRMBarCreateDateViewModel.AgentTypeStr =
                                _rtn.wData.wAgentTypeAP == "GAMBLERS" ? Lang.txtPlayer : Lang.wAgent;
                    } else {
                        UcCRMBarCreateDateViewModel.AgentTypeVis = Visibility.Collapsed;
                    }
                    //RecentTrade
                    UcCRMBRecentTradeViewModel.wLastHLDate = _rtn.wData.wLastHLDate != null ? _rtn.wData.wLastHLDate.Value.ToString(ConstantString.STR_DATEMINUTE) : string.Empty;





                } else {
                    //AgentProfile = null;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        public async void GetAgentFollow(string pAgentCodeIn) {
            GetAgentCRMBarByKeyRt _rt = new GetAgentCRMBarByKeyRt() {
                AgentCodeIn = pAgentCodeIn
            };
            try {
                GetAgentFollowRp _rtn = await __repository.GetAgentFollowAsync(_rt);
                GetAgentFollow_LeaderRp _rtnLeader = await __repository.GetAgentFollow_LeaderAsync(_rt);
                if (_rtn.wData != null) {
                    UcCRMBarAgentFollowViewModel.SetAgentFollowLstAndLeader(_rtn.wData.ToList(), _rtnLeader.wData == null ? null : _rtnLeader.wData.ToList());
                    UcCRMBarAgentFollowViewModel.MaxAgentIndex = UcCRMBarAgentFollowViewModel.AgentFollowLst.Count();
                    UcCRMBarAgentFollowViewModel.AgentIndex = 0;

                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        public async void GetAgentType(string pAgentCodeIn) {
            GetAgentCRMBarByKeyRt _rt = new GetAgentCRMBarByKeyRt() {
                AgentCodeIn = pAgentCodeIn,
                Type = "NOTDEVELOP"
            };
            try {
                GetAgentType_tagsRp _rtn = await __repository.GetAgentType_tagsAsync(_rt);
                if (_rtn.wData != null) {
                    UcCRMBarAgentTypeViewModel.AgentType_tagsList
                        = new ObservableCollection<SUNCRM_GetAgentType_tagsResult>(_rtn.wData);

                }
            } catch (Exception ex) {

                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        public async void GetAgentCredit(string pAgentCodeIn) {

            UcCRMBarAgentCreditViewModel.HasCredit = "";
            UcCRMBarAgentCreditViewModel.CreditRemark = "";
            GetAgentCRMBarByKeyRt _rt = new GetAgentCRMBarByKeyRt() {
                AgentCodeIn = pAgentCodeIn
            };
            try {
                //批額
                GetAgentCredit_SUNCRMRp _rtn = await __repository.GetAgentCredit_SUNCRMAsync(_rt);
                if (_rtn.wData != null) {
                    UcCRMBarAgentCreditViewModel.HasCredit = _rtn.wData.Select(x => x.wTtlRealOutStanding).FirstOrDefault() > 0 ? Lang.txtYes : Lang.txtNo;
                }

            } catch (Exception ex) {

                ShowMessage(DialogType.Error, ex.Message);
            }


        }

        public async void GetAgentCredit_tags(string pAgentCodeIn) {

            GetAgentCRMBarByKeyRt _rt = new GetAgentCRMBarByKeyRt() {
                AgentCodeIn = pAgentCodeIn
            };
            try {
                //借貸
                GetAgentCredit_tagsRp _rtn2 = await __repository.GetAgentCredit_tagsAsync(_rt);
                if (_rtn2.wData != null) {
                    foreach (SUNCRM_GetAgentCredit_tagsResult rs in _rtn2.wData) {
                        if (!string.IsNullOrEmpty(rs.wTitle)) {
                            UcCRMBarAgentCreditViewModel.CreditRemark = UcCRMBarAgentCreditViewModel.CreditRemark + (string.IsNullOrEmpty(UcCRMBarAgentCreditViewModel.CreditRemark) ? "" : "\n")
                                + rs.wTitle;
                        }
                    }
                }
            } catch (Exception ex) {

                ShowMessage(DialogType.Error, ex.Message);
            }


        }

        public async void GetAgentPerformance(string pAgentCodeIn) {
            string _AgentTypeAp = string.Empty;
            decimal _TotalRolling = 0;
            decimal _HighestRolling = 0;
            string _NormalColor = "#a0b6cc";
            string _HighestColor = "#55b85d";


            //GetAgentPerformance
            GetAgentCRMBarByKeyRt _rt = new GetAgentCRMBarByKeyRt() {
                AgentCodeIn = pAgentCodeIn
            };
            try {
                GetAgentPerformanceRp _rtn = await __repository.GetAgentPerformanceAsync(_rt);

                if (_rtn.wData != null) {
                    _AgentTypeAp = _rtn.wData.Select(x => x.wAgentTypeAP).FirstOrDefault() ?? "AGENT";
                    if (_AgentTypeAp == "")
                        _AgentTypeAp = "AGENT";
                    UcCRMBarAgentPerformanceViewModel.HighDepositCreditVis =
                        _rtn.wData.Select(x => x.wIsHighDepositCredit).FirstOrDefault() == 'Y' ? Visibility.Visible : Visibility.Collapsed;
                    UcCRMBarAgentPerformanceViewModel.SeniorAcVis =
                        _rtn.wData.Select(x => x.wIsSeniorAc).FirstOrDefault() == 'Y' ? Visibility.Visible : Visibility.Collapsed;
                    UcCRMBarAgentPerformanceViewModel.IsSPappCreditVis =
                        _rtn.wData.Select(x => x.wIsSPappCredit).FirstOrDefault() == 'Y' ? Visibility.Visible : Visibility.Collapsed;


                    UcCRMBarAgentPerformanceViewModel.HighestRollgHKD = ((_rtn.wData.Select(x => x.wHighestRollgHKD).FirstOrDefault() ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                }

                //GetAgentPerformanceRolling
                _rt = new GetAgentCRMBarByKeyRt() {
                    AgentCodeIn = pAgentCodeIn,
                    AgentTypeAP = _AgentTypeAp
                };
                GetAgentPerformance_RollingRp _rtn2 = await __repository.GetAgentPerformance_RollingAsync(_rt);

                if (_rtn2.wData != null) {
                    _TotalRolling = _rtn2.wData.Select(x => x.wRollingHKD).Sum() ?? 0;
                    _HighestRolling = _rtn2.wData.Select(x => x.wRollingHKD).Max() ?? 0;

                    decimal _CircleHeight = 20;
                    decimal _CircleWidth = 20;
                    decimal _CircleFontSize = 12;
                    string _CircleBackGroundColor = "White";
                    //int StartMonth = DateTime.Now.Month;
                    //int StartYear = DateTime.Now.Year;
                    //int CurMonth = StartMonth;
                    //int CurYear = StartYear;
                    int TotalMonthCount = _AgentTypeAp == "GAMBLERS" ? 12 : 6;
                    NearRollingMthNum = TotalMonthCount.ToString();
                    UcCRMBarAgentPerformanceViewModel.NearRollingtxt = Lang.txtNear + NearRollingMthNum + Lang.txtMthHighestRolling;
                    UcCRMBarAgentPerformanceViewModel.CircleLstVis = _AgentTypeAp == "GAMBLERS" ? Visibility.Visible : Visibility.Collapsed;
                    UcCRMBarAgentPerformanceViewModel.BarChartVis = _AgentTypeAp == "GAMBLERS" ? Visibility.Collapsed : Visibility.Visible;
                    List<CircleItem> CircleList = new List<CircleItem>();
                    List<BarCharItem> BarCharItemList = new List<CRMBar.BarCharItem>();

                    if (_AgentTypeAp != "GAMBLERS") {
                        _TotalRolling = _rtn2.wData.Where(x => x.wRollingHKD > 0).Select(x => x.wRollingHKD).Sum() ?? 0;


                        foreach (var item in _rtn2.wData.OrderBy(x => x.wYearMth)) {
                            decimal curRollingAmt = 0;

                            curRollingAmt = item.wRollingHKD ?? 0;

                            string _BarColor = item.wRank == 1 ? "#55b85d" : "#a0b6cc";

                            BarCharItemList.Add(new BarCharItem() {
                                BarColor = _BarColor,
                                BarHeight = GetBarChartHeight(curRollingAmt, _TotalRolling)

                            });
                        }

                        UcCRMBarAgentPerformanceViewModel.BarCharItemList = BarCharItemList;
                    } else {
                        foreach (var item in _rtn2.wData.OrderByDescending(x => x.wYearMth)) {


                            string _CircleColor = string.Empty;
                            string _CircleTextColor = string.Empty;
                            if (item.wRank == 1) {
                                _CircleColor = "#55b85d";
                                _CircleTextColor = "#002b58";
                            } else if (item.wRank == 2 || item.wRank == 3) {
                                _CircleColor = "#a0b6cc";
                                _CircleTextColor = "#002b58";
                            } else {
                                _CircleColor = "#e3eaf2";
                                _CircleTextColor = "#c9c9c9";
                            }

                            string MthText = item.wYearMth.Substring(4, 2);

                            CircleList.Add(new CircleItem() {
                                CircleHeight = _CircleHeight,
                                CircleWidth = _CircleWidth,
                                CircleFontSize = _CircleFontSize,
                                CircleBackGroundColor = _CircleBackGroundColor,
                                CircleColor = _CircleColor,
                                CircleText = MthText.Substring(0, 1) == "0" ? MthText.Substring(1, 1) : MthText,
                                CircleTextColor = _CircleTextColor

                            });
                        }

                        UcCRMBarAgentPerformanceViewModel.CircleItemList = CircleList;
                    }


                }
                //}
            } catch (Exception ex) {

                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        private string GetMthStr(int Mth) {
            string rtn = Mth.ToString().Length > 1 ? Mth.ToString() : "0" + Mth.ToString();
            return rtn;
        }

        private decimal GetBarChartHeight(decimal pRollingAmt, decimal pTotalRollingAmt) {

            if (pTotalRollingAmt == 0) {
                return 0;
            } else {
                decimal _MaxHeight = 100;
                decimal _rtn = (pRollingAmt / pTotalRollingAmt) * _MaxHeight;

                return _rtn;
            }
        }

        public async void GetAgentWinLoss(string pAgentCodeIn) {
            GetAgentCRMBarByKeyRt _rt = new GetAgentCRMBarByKeyRt() {
                AgentCodeIn = pAgentCodeIn
            };

            UcCRMBarAgentWinLossViewModel.ShowWinLossLocation = "macau"; //default

            try {
                GetAgentGamingProductsRp _rtn = await __repository.GetAgentGamingProductsAsync(_rt);
                if (_rtn.wData != null) {

                    UcCRMBarAgentWinLossViewModel.GetAgentGamingProductsList = _rtn.wData.ToList();

                }
            } catch (Exception ex) {

                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        public async void GetAgentWinLossDtl(string pAgentCodeIn) {
            GetAgentCRMBarByKeyRt _rt = new GetAgentCRMBarByKeyRt() {
                AgentCodeIn = pAgentCodeIn
            };

            try {

                GetAgentWinLossDtlRp _rtn2 = await __repository.GetAgentWinLossDtlAsync(_rt);
                if (_rtn2.wData.Count() > 0) {
                    UcCRMBarAgentWinLossViewModel.GetAgentWinLossDtlList = _rtn2.wData.ToList();
                }
            } catch (Exception ex) {

                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        public async void GetAgentLastActivity(string pAgentCodeIn) {

            UcCRMBarAgentLastCheckInViewModel.Title = Lang.txtLastCheckinDt + " | " + Lang.global_txtAmount;
            GetAgentCRMBarByKeyRt _rt = new GetAgentCRMBarByKeyRt() {
                AgentCodeIn = pAgentCodeIn
            };
            try {
                GetAgentLastActivityRp _rtn = await __repository.GetAgentLastActivityAsync(_rt);
                if (_rtn.wData != null) {

                    UcCRMBarAgentLastCheckInViewModel.LastCheck_AMT = "";

                    if (_rtn.wData.FirstOrDefault().wLastCheckinDt != null && _rtn.wData.FirstOrDefault().wLastCheckinAmtHKD != null) {
                        UcCRMBarAgentLastCheckInViewModel.LastCheck_AMT = _rtn.wData.FirstOrDefault().wLastCheckinDt.Value.ToString(ConstantString.STR_DATE)
                        + " | " +
                        (_rtn.wData.FirstOrDefault().wLastCheckinAmtHKD / 10000 ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);

                    }


                }
            } catch (Exception ex) {

                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        public async void GetAgentExpense(string pAgentCodeIn) {
            string TitleStr = __AgentType == "GAMBLERS" ? Lang.txtActiveMonth : Lang.txtMonthly;
            UcCRMBarAgentExpensesViewModel.Title = Lang.txtwAvgExpAmt + " (" + TitleStr + ")";
            decimal TotalAmount = 0;
            GetAgentCRMBarByKeyRt _rt = new GetAgentCRMBarByKeyRt() {
                AgentCodeIn = pAgentCodeIn
            };

            try {
                GetAgentExpensesRp _rtn = await __repository.GetAgentExpensesAsync(_rt);
                if (_rtn.wData != null && _rtn.wData.Count() > 0) {
                    UcCRMBarAgentExpensesViewModel.wAvgExpAmtHKD
                        = (_rtn.wData.FirstOrDefault().wAvgExpAmtHKD ?? 0).ToString(ConstantString.STR_AMT_FORMAT_TWO);
                    UcCRMBarAgentExpensesViewModel.wSuggestRefuneAmtHKD
                        = (_rtn.wData.FirstOrDefault().wSuggestRefuneAmtHKD ?? 0).ToString(ConstantString.STR_AMT_FORMAT_TWO);

                    TotalAmount = _rtn.wData.FirstOrDefault().wAmountHKD_eat ?? 0 +
                                  _rtn.wData.FirstOrDefault().wAmountHKD_entertain ?? 0 +
                                  _rtn.wData.FirstOrDefault().wAmountHKD_shop ?? 0 +
                                  _rtn.wData.FirstOrDefault().wAmountHKD_stay ?? 0 +
                                  _rtn.wData.FirstOrDefault().wAmountHKD_tran ?? 0;

                    List<Icon> Iconlst = new List<Icon>();

                    Iconlst.Add(new Icon() {
                        BackColor = "#fecfea",
                        RatioColor = (_rtn.wData.FirstOrDefault().wAmountHKD_eat ?? 0 / TotalAmount) == 0 ? "#fecfea" : "#f460b5",
                        BackOffset = 1 - (_rtn.wData.FirstOrDefault().wAmountHKD_eat ?? 0 / TotalAmount),
                        RatioOffset = (_rtn.wData.FirstOrDefault().wAmountHKD_eat ?? 0 / TotalAmount),
                        Text = Lang.txtEat
                    });

                    Iconlst.Add(new Icon() {
                        BackColor = "#f2e0ba",
                        RatioColor = (_rtn.wData.FirstOrDefault().wAmountHKD_eat ?? 0 / TotalAmount) == 0 ? "#f2e0ba" : "#e6b856",
                        BackOffset = 1 - (_rtn.wData.FirstOrDefault().wAmountHKD_stay ?? 0 / TotalAmount),
                        RatioOffset = (_rtn.wData.FirstOrDefault().wAmountHKD_stay ?? 0 / TotalAmount),
                        Text = Lang.txtLive
                    });

                    Iconlst.Add(new Icon() {
                        BackColor = "#f2b5b5",
                        RatioColor = (_rtn.wData.FirstOrDefault().wAmountHKD_eat ?? 0 / TotalAmount) == 0 ? "#f2b5b5" : "#d55c5c",
                        BackOffset = 1 - (_rtn.wData.FirstOrDefault().wAmountHKD_tran ?? 0 / TotalAmount),
                        RatioOffset = (_rtn.wData.FirstOrDefault().wAmountHKD_tran ?? 0 / TotalAmount),
                        Text = Lang.txtWalk
                    });

                    Iconlst.Add(new Icon() {
                        BackColor = "#bed8c0",
                        RatioColor = (_rtn.wData.FirstOrDefault().wAmountHKD_eat ?? 0 / TotalAmount) == 0 ? "#bed8c0" : "#55b85d",
                        BackOffset = 1 - (_rtn.wData.FirstOrDefault().wAmountHKD_shop ?? 0 / TotalAmount),
                        RatioOffset = (_rtn.wData.FirstOrDefault().wAmountHKD_shop ?? 0 / TotalAmount),
                        Text = Lang.txtShopping
                    });

                    Iconlst.Add(new Icon() {
                        BackColor = "#bee5e8",
                        RatioColor = (_rtn.wData.FirstOrDefault().wAmountHKD_eat ?? 0 / TotalAmount) == 0 ? "#bee5e8" : "#39d1db",
                        BackOffset = 1 - (_rtn.wData.FirstOrDefault().wAmountHKD_entertain ?? 0 / TotalAmount),
                        RatioOffset = (_rtn.wData.FirstOrDefault().wAmountHKD_entertain ?? 0 / TotalAmount),
                        Text = Lang.txtFun
                    });

                    UcCRMBarAgentExpensesViewModel.IconList = Iconlst;
                }
            } catch (Exception ex) {

                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        public async void GetAgentCheckIn(string pAgentCodeIn) {
            GetAgentCRMBarByKeyRt _rt = new GetAgentCRMBarByKeyRt() {
                AgentCodeIn = pAgentCodeIn
            };
            try {
                GetAgentCheckInRp _rtn = await __repository.GetAgentCheckInAsync(_rt);
                if (_rtn.wData != null) {
                    UcCRMBarAgentCheckInViewModel.AgentCheckInLst = _rtn.wData.ToList();
                    UcCRMBarAgentCheckInViewModel.Index = 0;
                }

            } catch (Exception ex) {

                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        public async void GetAgentCheckIn_Tags(string pAgentCodeIn) {
            GetAgentCRMBarByKeyRt _rt = new GetAgentCRMBarByKeyRt() {
                AgentCodeIn = pAgentCodeIn
            };
            try {

                GetAgentCheckIn_tagsRp _rtn2 = await __repository.GetAgentCheckIn_tagsAsync(_rt);
                if (_rtn2.wData.Count() > 0) {
                    //UcCRMBarAgentCheckInViewModel.AgentCheckIn_tagsLst = _rtn2.wData.ToList();
                    UcCRMBarAgentCheckInViewModel.wTitle = _rtn2.wData.FirstOrDefault().wTitle;
                    UcCRMBarAgentCheckInViewModel.wTextColor = _rtn2.wData.FirstOrDefault().wTextColor;
                    UcCRMBarAgentCheckInViewModel.wBGColor = _rtn2.wData.FirstOrDefault().wBGColor;
                }

            } catch (Exception ex) {

                ShowMessage(DialogType.Error, ex.Message);
            }
        }


        #endregion public functions




    }




}