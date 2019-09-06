using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows;

namespace RollsMary.Base.ViewModel.UserControls.CRMBar {
    public class UcCRMRightBarAgentPerformanceViewModel : ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMBarAgentScheduleViewModel>(TypeKey);
        }
        #region private properties

        private Service.BaseRepository __repository = new Service.BaseRepository();
        private AuthorizedModel __Authorized = null;
        public RelayCommand<object> ShowDtl_Command { get; private set; }
        #endregion private properties
        public UcCRMRightBarAgentPerformanceViewModel() {
            ShowDtl_Command = new RelayCommand<object>((param) => Check_Detail(param as string));


            wTitle = Lang.txtAchievements;
            wTitleImage = "/RollsMary.Share;Component/Resources/images/CRMBarImage/CRMBarPerformance.png";
        }

        #region commands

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




        private bool __IsShowTab = false;
        public bool IsShowTab { get { return __IsShowTab; } set { Set(() => IsShowTab, ref __IsShowTab, value); } }


        private SUNCRM_GetAgentPerformanceResult _AgentPerformanceData;
        public SUNCRM_GetAgentPerformanceResult AgentPerformanceData {
            get { return _AgentPerformanceData; }
            set {
                Set(() => AgentPerformanceData, ref _AgentPerformanceData, value);
            }
        }


        private List<BarCharItem> _BarCharItemList;
        public List<BarCharItem> BarCharItemList {
            get { return _BarCharItemList; }
            set {
                Set(() => BarCharItemList, ref _BarCharItemList, value);
            }
        }

        private List<CircleItem> __CircleItemList;

        public List<CircleItem> CircleItemList {
            get { return __CircleItemList; }
            set {
                Set(() => CircleItemList, ref __CircleItemList, value);
            }
        }

        private Visibility __HighDepositCreditVis;
        public Visibility HighDepositCreditVis {
            get { return __HighDepositCreditVis; }
            set {
                Set(() => HighDepositCreditVis, ref __HighDepositCreditVis, value);
            }
        }

        private Visibility __SeniorAcVis;
        public Visibility SeniorAcVis {
            get { return __SeniorAcVis; }
            set {
                Set(() => SeniorAcVis, ref __SeniorAcVis, value);
            }
        }

        private Visibility __IsSPappCreditVis;
        public Visibility IsSPappCreditVis {
            get { return __IsSPappCreditVis; }
            set {
                Set(() => IsSPappCreditVis, ref __IsSPappCreditVis, value);
            }
        }

        private Visibility __BarChartVis;
        public Visibility BarChartVis {
            get { return __BarChartVis; }
            set {
                Set(() => BarChartVis, ref __BarChartVis, value);
            }
        }

        private Visibility __CircleLstVis;
        public Visibility CircleLstVis {
            get { return __CircleLstVis; }
            set {
                Set(() => CircleLstVis, ref __CircleLstVis, value);
            }
        }

        //private string __HighestRollgHKD;
        //public string HighestRollgHKD {
        //    get { return __HighestRollgHKD; }
        //    set {
        //        Set(() => HighestRollgHKD, ref __HighestRollgHKD, value);
        //    }
        //}

        private string __NearRollingMthNum = "6";
        public string NearRollingMthNum {
            get { return __NearRollingMthNum; }
            set {
                Set(() => NearRollingMthNum, ref __NearRollingMthNum, value);
            }
        }

        private string __NearRollingtxt;
        public string NearRollingtxt {
            get { return __NearRollingtxt; }
            set {
                Set(() => NearRollingtxt, ref __NearRollingtxt, value);
            }
        }

        #endregion

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "CRM_RIGHT_BAR";
        }
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                default:
                    __Authorized = Authorized;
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
                    string _crmBarFunctionCd = "CRMBAR_RIGHT_PERFORMANCE";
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
                case "CRMBAR_RIGHT_PERFORMANCE":
                    IsShowTab = !IsShowTab;
                    if (IsShowTab) {
                        LoadData(wAgentCodeIn);
                    }
                    break;
            }
        }
        public void LoadData(string pAgentCodeIn) {
            if (wAgentCodeIn != pAgentCodeIn)
                wAgentCodeIn = pAgentCodeIn;

            if (IsShowTab) {

                GetAgentPerformance(pAgentCodeIn);
                //GetAgentPerformanceRolling(pAgentCodeIn);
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


                    AgentPerformanceData = _rtn.wData.ToList().FirstOrDefault();


                    _AgentTypeAp = _rtn.wData.Select(x => x.wAgentTypeAP).FirstOrDefault() ?? "AGENT";
                    if (_AgentTypeAp == "")
                        _AgentTypeAp = "AGENT";
                    HighDepositCreditVis =
                        _rtn.wData.Select(x => x.wIsHighDepositCredit).FirstOrDefault() == 'Y' ? Visibility.Visible : Visibility.Collapsed;
                    SeniorAcVis =
                        _rtn.wData.Select(x => x.wIsSeniorAc).FirstOrDefault() == 'Y' ? Visibility.Visible : Visibility.Collapsed;
                    IsSPappCreditVis =
                        _rtn.wData.Select(x => x.wIsSPappCredit).FirstOrDefault() == 'Y' ? Visibility.Visible : Visibility.Collapsed;


                    // HighestRollgHKD = ((_rtn.wData.Select(x => x.wHighestRollgHKD).FirstOrDefault() ?? 0) / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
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

                    decimal _CircleHeight = 25;
                    decimal _CircleWidth = 25;
                    decimal _CircleFontSize = 12;
                    string _CircleBackGroundColor = "White";
                    int TotalMonthCount = _AgentTypeAp == "GAMBLERS" ? 12 : 6;
                    NearRollingMthNum = TotalMonthCount.ToString();
                    NearRollingtxt = Lang.txtNear + NearRollingMthNum + Lang.txtMthHighestRolling;
                    CircleLstVis = _AgentTypeAp == "GAMBLERS" ? Visibility.Visible : Visibility.Collapsed;
                    BarChartVis = _AgentTypeAp == "GAMBLERS" ? Visibility.Collapsed : Visibility.Visible;
                    List<CircleItem> CircleList = new List<CircleItem>();
                    List<BarCharItem> BarCharList = new List<CRMBar.BarCharItem>();


                    if (_AgentTypeAp != "GAMBLERS") {
                        _TotalRolling = _rtn2.wData.Select(x => x.wRollingHKD).Sum() ?? 0;


                        foreach (var item in _rtn2.wData.OrderBy(x => x.wYearMth)) {
                            decimal curRollingAmt = 0;

                            curRollingAmt = item.wRollingHKD ?? 0;

                            string _BarColor = item.wRank == 1 ? "#55b85d" : "#a0b6cc";

                            BarCharList.Add(new BarCharItem() {
                                BarColor = _BarColor,
                                BarHeight = GetBarChartHeight(curRollingAmt, _TotalRolling)

                            });
                        }

                        this.BarCharItemList = BarCharList;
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

                        CircleItemList = CircleList;
                    }


                }
                //}
            } catch (Exception ex) {

                ShowMessage(DialogType.Error, ex.Message);
            }
        }


        //public async void GetAgentPerformance(string pAgentCodeIn) {
        //    //IsBusy = true;

        //    try {
        //        GetAgentPerformanceRp _rtn = await __repository.GetAgentPerformanceAsync(new GetAgentCRMBarByKeyRt() {
        //            AgentCodeIn = pAgentCodeIn
        //        });

        //        if (_rtn.wData != null) {
        //            AgentPerformanceData = _rtn.wData.ToList().FirstOrDefault();

        //        }

        //    } catch (Exception ex) {
        //        ShowMessage(DialogType.Error, ex.Message);

        //    }
        //    //finally {
        //    //    IsBusy = false;
        //    //}


        // }



        //public async void GetAgentPerformanceRolling(string pAgentCodeIn) {
        //    IsBusy = true;

        //    Decimal _TotalRolling = 0;

        //    try {
        //        GetAgentPerformance_RollingRp _rtn = await __repository.GetAgentPerformance_RollingAsync(new GetAgentCRMBarByKeyRt() {
        //            AgentCodeIn = pAgentCodeIn,
        //            AgentTypeAP = "AGENT"
        //        });

        //        if (_rtn.wData != null) {
        //            List<BarCharItem> _list = new List<BarCharItem>();

        //            _TotalRolling = _rtn.wData.Select(x => x.wRollingHKD).Sum() ?? 0;


        //            foreach (var item in _rtn.wData.OrderBy(x => x.wYearMth)) {
        //                decimal curRollingAmt = 0;

        //                curRollingAmt = item.wRollingHKD ?? 0;

        //                string _BarColor = item.wRank == 1 ? "#55b85d" : "#a0b6cc";

        //                _list.Add(new BarCharItem() {
        //                    BarColor = _BarColor,
        //                    BarHeight = GetBarChartHeight(curRollingAmt, _TotalRolling)

        //                });
        //            }

        //            this.BarCharItemList = _list;


        //        }

        //    } catch (Exception ex) {
        //        ShowMessage(DialogType.Error, ex.Message);

        //    } finally {
        //        IsBusy = false;
        //    }


        //}


        private string GetMthStr(int Mth) {
            string rtn = Mth.ToString().Length > 1 ? Mth.ToString() : "0" + Mth.ToString();
            return rtn;
        }

        private decimal GetBarChartHeight(decimal pRollingAmt, decimal pTotalRollingAmt) {
            decimal _MaxHeight = 100;
            decimal _rtn = pTotalRollingAmt > 0 ? (pRollingAmt / pTotalRollingAmt) * _MaxHeight : 0;
            _rtn = _rtn > 0 && _rtn < 5 ? 5 : _rtn;
            //_rtn = _rtn < 5 ? 100 : _rtn;
            return _rtn;



        }


        #endregion private functions
    }


}

