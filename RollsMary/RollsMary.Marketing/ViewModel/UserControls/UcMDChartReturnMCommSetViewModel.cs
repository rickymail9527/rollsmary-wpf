using RollsMary.Base.Model.Messages;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls.Chart;
using RollsMary.Marketing.Helpers;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst.Marketing;
using RollsMary.Share.Models.Chart;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Marketing.ViewModel.UserControls {
    public class UcMDChartReturnMCommSetViewModel : ViewModelBase {

        public override void Cleanup() {

            if (_UcChartXYStackedBarViewModel_ReturnMCommission_Year != null) {
                _UcChartXYStackedBarViewModel_ReturnMCommission_Year.Cleanup();
            }

            if (_UcChartXYStackedBarViewModel_ReturnMCommission_Month != null) {
                _UcChartXYStackedBarViewModel_ReturnMCommission_Month.Cleanup();
            }

            if (_UcChartXYStackedBarViewModel_ReturnMCommission_CurrentMonth != null) {
                _UcChartXYStackedBarViewModel_ReturnMCommission_CurrentMonth.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcMDChartReturnMCommSetViewModel>(TypeKey);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);


        }

        private MarketingRepository __repository = new MarketingRepository();
        private bool __visActive = true;
        private GetMD_AgentDataAnalysis_V2_MarkerCommRt __request;

        public bool VisActive {
            get { return __visActive; }
            set { Set(() => VisActive, ref __visActive, value); }
        }

        private bool __visInactive = false;
        public bool VisInactive {
            get { return __visInactive; }
            set { Set(() => VisInactive, ref __visInactive, value); }
        }

        private List<GetMD_AgentDataAnalysis_V2_MarkerCommResult> __resultList;
        public List<GetMD_AgentDataAnalysis_V2_MarkerCommResult> ResultList {
            get { return __resultList; }
            set { Set(() => ResultList, ref __resultList, value); }
        }

        private List<GetMD_AgentDataAnalysis_V2_MarkerComm_IOURTNRatioResult> __IOURTNRatioList;
        public List<GetMD_AgentDataAnalysis_V2_MarkerComm_IOURTNRatioResult> IOURTNRatioList {
            get { return __IOURTNRatioList; }
            set { Set(() => IOURTNRatioList, ref __IOURTNRatioList, value); }
        }

        private int __EndYear = DateTime.Now.Year;
        private int __StartYear = DateTime.Now.Year - 6;
        private int __SelectedYear;
        public int SelectedYear {
            get { return __SelectedYear; }
            set {
                Set(() => SelectedYear, ref __SelectedYear, value);
                UcChartXYStackedBarViewModel_ReturnMCommission_Month.ChartTitle = value.ToString() + "年 " + Lang.txtMDChartType_ReturnMCommission;
                //RaisePropertyChanged("UcChartXYStackedBarViewModel_ReturnMCommission_Month");
            }
        }

        private UcChartXYStackedVerticalViewModel _UcChartXYStackedBarViewModel_ReturnMCommission_Year;
        public UcChartXYStackedVerticalViewModel UcChartXYStackedBarViewModel_ReturnMCommission_Year {
            get {
                if (_UcChartXYStackedBarViewModel_ReturnMCommission_Year == null) {
                    _UcChartXYStackedBarViewModel_ReturnMCommission_Year = new UcChartXYStackedVerticalViewModel() {
                        ChartTitle = __StartYear.ToString() + "-" + __EndYear.ToString() + "年 " + Lang.txtMDChartType_ReturnMCommission,
                        ChartHeight = 400,
                        ChartWidth = 500,
                        AxisXTitle = string.Format("({0})", Lang.txtYearOption),
                        AxisYTitle = string.Format("({0})", Lang.global_txt10k),
                        ColorOptList = MDChartContactColorOptLst.OptionsReturnMCommSetColor,
                        HorizontalBar = true

                    };
                }
                return _UcChartXYStackedBarViewModel_ReturnMCommission_Year;
            }
        }

        private UcChartXYStackedVerticalViewModel _UcChartXYStackedBarViewModel_ReturnMCommission_Month;
        public UcChartXYStackedVerticalViewModel UcChartXYStackedBarViewModel_ReturnMCommission_Month {
            get {
                if (_UcChartXYStackedBarViewModel_ReturnMCommission_Month == null) {
                    _UcChartXYStackedBarViewModel_ReturnMCommission_Month = new UcChartXYStackedVerticalViewModel() {
                        ChartTitle = Lang.txtMDChartType_ReturnMCommission,
                        ChartHeight = 400,
                        ChartWidth = 500,
                        AxisXTitle = string.Format("({0})",Lang.wMontly),
                        AxisYTitle = string.Format("({0})", Lang.global_txt10k),
                        ColorOptList = MDChartContactColorOptLst.OptionsReturnMCommSetColor,
                        HorizontalBar = true

                    };
                }
                return _UcChartXYStackedBarViewModel_ReturnMCommission_Month;
            }
        }

        //本月回M率
        private UcChartXYStackedVerticalViewModel _UcChartXYStackedBarViewModel_ReturnMCommission_CurrentMonth;
        public UcChartXYStackedVerticalViewModel UcChartXYStackedBarViewModel_ReturnMCommission_CurrentMonth {
            get {
                if (_UcChartXYStackedBarViewModel_ReturnMCommission_CurrentMonth == null) {
                    _UcChartXYStackedBarViewModel_ReturnMCommission_CurrentMonth = new UcChartXYStackedVerticalViewModel() {
                        ChartTitle = Lang.txtThisMonthReturnMComm,
                        ChartHeight = 400,
                        ChartWidth = 500,
                        AxisXTitle = "",
                        AxisYTitle = "(%)",
                        ColorOptList = MDChartContactColorOptLst.OptionsReturnMCommSetColor,
                        HorizontalBar = true

                    };
                }
                return _UcChartXYStackedBarViewModel_ReturnMCommission_CurrentMonth;
            }
        }



        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.UCMDCHARTRETURNMCOMM;
            LoadRegisterData();
            base.Set_ViewModel();
        }

        private void LoadRegisterData() {
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
        }





        private void OnCreatePageFromChart(ChartDisplayModelMessage _message) {
            //switch (_message.wGroupTypeCode) {
            //    //case "MDChartReturnMCommSet_Active":
            //    //    this.VisActive = true;
            //    //    this.VisInactive = false;
            //    //    break;
            //    //case "MDChartReturnMCommSet_Month":
            //    //    this.VisActive = false;
            //    //    this.VisInactive = true;
            //    //    break;


            //}
            string selectedYear = "";

            if (!string.IsNullOrEmpty(_message.wGroupTypeCode)) {
                if (_message.wGroupTypeCode.Contains("MDChartReturnMCommSet_Year_1")) {
                    this.VisActive = false;
                    this.VisInactive = true;
                    selectedYear = _message.wGroupTypeCode.Replace("MDChartReturnMCommSet_Year_1", "");
                    SelectedYear = int.Parse(selectedYear);
                    LoadChart(selectedYear);
                    return;
                }

                if (_message.wGroupTypeCode.Contains("MDChartReturnMCommSet_Year")) {
                    this.VisActive = false;
                    this.VisInactive = true;
                    selectedYear = _message.wGroupTypeCode.Replace("MDChartReturnMCommSet_Year", "");
                    SelectedYear = int.Parse(selectedYear);
                    LoadChart(selectedYear);
                }
            }
        }

        //public void SetRequest(long pUsrRid, string pYearMth, string pLineGrp, string pRole, long pTeamRID) {
        //    //__request = new GetMD_AgentDataAnalysis_V2_MarkerCommRt() {
        //    //    pUsrRid = pUsrRid,
        //    //    pYearMth = pYearMth,
        //    //    pLineGrp = pLineGrp,
        //    //    pRole = pRole,
        //    //    pTeamRID = pTeamRID
        //    //};

        //    //__request = new GetMD_AgentDataAnalysis_V2_MarkerCommRt() {
        //    //    pUsrRid = 0,
        //    //    pYearMth = "201802",
        //    //    pLineGrp = "",
        //    //    pRole = "LEADER",
        //    //    pTeamRID = 0
        //    //};

        //    __EndYear = int.Parse(pYearMth.Substring(0, 4));
        //    __StartYear = __EndYear - 6;
        //}

        public void LoadData(List<GetMD_AgentDataAnalysis_V2_MarkerCommResult> pList) {
            try {
                LoadRegisterData();
                IsBusy = true;
                ResultList = new List<GetMD_AgentDataAnalysis_V2_MarkerCommResult>();
                if (pList.Count() > 0) {
                    ResultList = pList;
                    __StartYear = int.Parse(ResultList.Select(a => a.wFirstGroupCode).Min());
                    __EndYear = int.Parse(ResultList.Select(a => a.wFirstGroupCode).Max());

                    //update chart title
                    UcChartXYStackedBarViewModel_ReturnMCommission_Year.ChartTitle = __StartYear.ToString() + "-" + __EndYear.ToString() + "年 " + Lang.txtMDChartType_ReturnMCommission;
                    LoadChart();
                    LoadBarCharData_Month(__EndYear.ToString());
                } else {

                }
                //GetMD_AgentDataAnalysis_V2_MarkerCommRp _u = await __repository.GetMD_AgentDataAnalysis_V2_MarkerComm(__request);
                //ResultList = new List<GetMD_AgentDataAnalysis_V2_MarkerCommResult>();
                //if (_u.msg == "OK" && _u.wLst != null) {
                //    _u.wLst.ToList().ForEach(q => ResultList.Add(q.CastWithPropertyNames<GetMD_AgentDataAnalysis_V2_MarkerCommResult>()));
                //} else {
                //    ShowMessage(DialogType.Error, Lang.global_msgError + _u.msg);
                //}
                //LoadChartPieData();
                //if (!string.IsNullOrEmpty(year)) LoadBarCharMonth(year);
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        public void LoadData_IOURTNRatio(List<GetMD_AgentDataAnalysis_V2_MarkerComm_IOURTNRatioResult> pList) {
            try {
                LoadRegisterData();
                IsBusy = true;
                IOURTNRatioList = new List<GetMD_AgentDataAnalysis_V2_MarkerComm_IOURTNRatioResult>();
                if (pList.Count() > 0) {
                    IOURTNRatioList = pList;
                    LoadChart_IOURTNRatio();
                } else {

                }

            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        public void LoadChart(string year = "") {
            if (string.IsNullOrEmpty(year)) {
                _UcChartXYStackedBarViewModel_ReturnMCommission_Year.Cleanup();
                LoadBarChartData_Year();
            }
            if (!string.IsNullOrEmpty(year)) {
                _UcChartXYStackedBarViewModel_ReturnMCommission_Month.Cleanup();
                LoadBarCharData_Month(year);
            }
        }

        public void LoadChart_IOURTNRatio() {
            _UcChartXYStackedBarViewModel_ReturnMCommission_CurrentMonth.Cleanup();
            LoadBarChartData_IOURTNRatio();
        }

        public void LoadBarChartData_Year() {
            List<ChartXYBarModel> year_list = ChartDbUtil.GetXYBarDataList(ResultList, MDChartGroupType.ReturnMCommSet_Year, wColorCnt: _UcChartXYStackedBarViewModel_ReturnMCommission_Year.ColorOptList.Count());
            UcChartXYStackedBarViewModel_ReturnMCommission_Year.BarDataList = null;
            UcChartXYStackedBarViewModel_ReturnMCommission_Year.BarDataList = year_list;
        }

        public void LoadBarChartData_IOURTNRatio() {
            List<ChartXYBarModel> list = ChartDbUtil.GetXYBarDataList(IOURTNRatioList, MDChartGroupType.ReturnMCommSet_IOURTNRatio, wColorCnt: _UcChartXYStackedBarViewModel_ReturnMCommission_CurrentMonth.ColorOptList.Count());
            UcChartXYStackedBarViewModel_ReturnMCommission_CurrentMonth.BarDataList = null;
            UcChartXYStackedBarViewModel_ReturnMCommission_CurrentMonth.BarDataList = list;
        }

        public void LoadBarCharData_Month(string year) {
            int tenthousand = 10000;
            List<ChartXYBarModel> month_list = new List<ChartXYBarModel>();

            //已還款
            List<ChartXYBarModel> barData_Paid = ResultList.Where(a => a.wFirstGroupCode == year).Select(g => new ChartXYBarModel {
                // wBarValue = Convert.ToInt32(g.wGroupAmtHKD) == 0 ? replacezero : Convert.ToInt32(g.wGroupAmtHKD / 10000),
                wBarValue = Convert.ToInt32(g.wGroupOtherAmtHKD / tenthousand),
                //wBarDesc = "已收佣金: " + (g.wGroupOtherAmtHKD / tenthousand).GetValueOrDefault().ToString("0.##") + "萬" + Environment.NewLine +
                //                "未收佣金: " + ((g.wGroupAmtHKD - g.wGroupOtherAmtHKD) / tenthousand).GetValueOrDefault().ToString("0.##") + "萬",

                wBarDesc = string.Format("{0}: {1}{2}" + Environment.NewLine + "{3}: {4}{5}",
                Lang.txtReturnMCommission,
                (g.wGroupOtherAmtHKD / tenthousand).GetValueOrDefault().ToString("0.##"),
                Lang.global_txt10k,
                Lang.txtNotReturnMCommission,
                ((g.wGroupAmtHKD - g.wGroupOtherAmtHKD) / tenthousand).GetValueOrDefault().ToString("0.##"),
                Lang.global_txt10k),

                wArgumentDesc = g.wSecondGroupName,
                // wArgumentDesc = "",
                wGroupTypeCode = "MDChartReturnMCommSet_Month" + g.wFirstGroupCode + g.wSecondGroupCode,
                wGroupTypeCode2 = "MDChartReturnMCommSet_Month" + g.wFirstGroupCode + g.wSecondGroupCode,
                wGroupAgentList = g.wGroupAgentList
            }
            ).ToList();

            //未還款
            List<ChartXYBarModel> barData_Debt = ResultList.Where(a => a.wFirstGroupCode == year).Select(g => new ChartXYBarModel {
                //wBarValue = (Convert.ToInt32(g.wGroupAmtHKD / 10000) - Convert.ToInt32(g.wGroupOtherAmtHKD / 10000)) == 0 ? replacezero : (Convert.ToInt32(g.wGroupAmtHKD / 10000) - Convert.ToInt32(g.wGroupOtherAmtHKD / 10000)),
                wBarValue = Convert.ToInt32((g.wGroupAmtHKD - (g.wGroupOtherAmtHKD)) / tenthousand),
                //wBarDesc = "已收佣金: " + (g.wGroupOtherAmtHKD / tenthousand).GetValueOrDefault().ToString("0.##") + "萬" + Environment.NewLine +
                //                "未收佣金: " + ((g.wGroupAmtHKD - g.wGroupOtherAmtHKD) / tenthousand).GetValueOrDefault().ToString("0.##") + "萬",

                wBarDesc = string.Format("{0}: {1}{2}" + Environment.NewLine + "{3}: {4}{5}",
                Lang.txtReturnMCommission,
                (g.wGroupOtherAmtHKD / tenthousand).GetValueOrDefault().ToString("0.##"),
                Lang.global_txt10k,
                Lang.txtNotReturnMCommission,
                ((g.wGroupAmtHKD - g.wGroupOtherAmtHKD) / tenthousand).GetValueOrDefault().ToString("0.##"),
                Lang.global_txt10k),



                wArgumentDesc = g.wSecondGroupName,
                //  wArgumentDesc = "",
                wGroupTypeCode = "MDChartReturnMCommSet_Month_1" + g.wFirstGroupCode + g.wSecondGroupCode,
                wGroupTypeCode2 = "MDChartReturnMCommSet_Month_1" + g.wFirstGroupCode + g.wSecondGroupCode,
                wGroupAgentList = g.wGroupOtherAgentList
            }
           ).ToList();

            for (int i = 0; i < barData_Paid.Count; i++) {
                ChartXYBarModel data = barData_Paid[i];
                month_list.Add(GetNewChartXYBar(data.wBarValue, data.wBarDesc, data.wArgumentDesc, data.wGroupTypeCode, data.wGroupTypeCode2, data.wGroupAgentList));
                data = barData_Debt[i];
                month_list.Add(GetNewChartXYBar(data.wBarValue, data.wBarDesc, data.wArgumentDesc, data.wGroupTypeCode, data.wGroupTypeCode2, data.wGroupAgentList));
            }
            UcChartXYStackedBarViewModel_ReturnMCommission_Month.BarDataList = null;
            UcChartXYStackedBarViewModel_ReturnMCommission_Month.BarDataList = month_list;
        }


        private static ChartXYBarModel GetNewChartXYBar(int pBarValue, string pBarDesc, string pArgumentDesc, string pGroupTypeCode, string pFirstGroupTypeCode = "", string pGroupAgentList = "") {
            return new ChartXYBarModel() {
                wBarValue = pBarValue,
                wBarDesc = pBarDesc,
                wArgumentDesc = pArgumentDesc,
                wGroupTypeCode = pGroupTypeCode,
                wGroupTypeCode2 = pFirstGroupTypeCode,
                wGroupAgentList = pGroupAgentList
            };
        }


    }

}

