using RollsMary.Base.Model.Messages;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls.Chart;
using RollsMary.Marketing.Helpers;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Model;
using RollsMary.Marketing.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst.Marketing;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Marketing.ViewModel.UserControls {
    public class UcMDChartTeamMemberCompareViewModel : ViewModelBase {
        public override void Cleanup() {

            if (BarChartLst != null) {
                BarChartLst = null;
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcMDChartIOURtnRatioViewModel>(TypeKey);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
        }

        private MarketingRepository __repository = new MarketingRepository();


        private List<GetMDTeamMemberList_MDD_V2Result> __SelectedTeamLst;
        public List<GetMDTeamMemberList_MDD_V2Result> SelectedTeamLst {
            get { return __SelectedTeamLst; }
            set { Set(() => SelectedTeamLst, ref __SelectedTeamLst, value); }
        }


        private List<BarChartModel> _BarChartLst;
        public List<BarChartModel> BarChartLst {
            get {

                return _BarChartLst;
            }
            set {
                Set(() => BarChartLst, ref _BarChartLst, value);
            }
        }



        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.UCMDCHARTNOOFDAYS;
            LoadRegisterData();
            base.Set_ViewModel();
        }

        public void LoadData() {
            LoadTeamMemberCompare();
        }

        //public void SetRequest(long pUsrRid, string pYearMth, string pLineGrp, string pRole, long pTeamRID, List<GetMDTeamList_MDD_V2Result> pList) {
        //    __request = new GetMD_AgentDataAnalysis_V2Rt() {
        //        pUsrRid = pUsrRid,
        //        pYearMonth = pYearMth,
        //        pLineGrp = pLineGrp,
        //        pRole = pRole,
        //        pTeamRID = pTeamRID

        //    };

        //    SelectedTeamLst = pList;
        //}

        private void LoadTeamMemberCompare() {
            try {
                IsBusy = true;
                this.BarChartLst = new List<BarChartModel>();
                LoadBarCharList();




            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadBarCharList() {
            #region Properities
            List<BarChartModel> _RtnLst = new List<BarChartModel>();

            BarChartModel _ChartKPITotal = new BarChartModel();
            BarChartModel _ChartKPIInPlace = new BarChartModel();
            BarChartModel _ChartOnDuty = new BarChartModel();
            BarChartModel _ChartBookingAgentRatio = new BarChartModel();
            BarChartModel _ChartKPIArea = new BarChartModel();
            BarChartModel _ChartKPIProduct = new BarChartModel();
            BarChartModel _ChartKPIBonus = new BarChartModel();
            BarChartModel _ChartKPIKPINewMarkerAgent = new BarChartModel();
            BarChartModel _ChartKPIRollingRatio = new BarChartModel();
            BarChartModel _ChartKPIMarkerRtnRatio = new BarChartModel();
            BarChartModel _ChartTotalAgentCnt = new BarChartModel();
            BarChartModel _ChartActiveAgentCnt = new BarChartModel();

            List<GetMD_AgentDataAnalysisV2Result> _ChartKPITotalLst = new List<GetMD_AgentDataAnalysisV2Result>();
            List<GetMD_AgentDataAnalysisV2Result> _ChartKPIInPlaceLst = new List<GetMD_AgentDataAnalysisV2Result>();
            List<GetMD_AgentDataAnalysisV2Result> _ChartOnDutyLst = new List<GetMD_AgentDataAnalysisV2Result>();
            List<GetMD_AgentDataAnalysisV2Result> _ChartBookingAgentRatioLst = new List<GetMD_AgentDataAnalysisV2Result>();
            List<GetMD_AgentDataAnalysisV2Result> _ChartKPIAreaLst = new List<GetMD_AgentDataAnalysisV2Result>();
            List<GetMD_AgentDataAnalysisV2Result> _ChartKPIProductLst = new List<GetMD_AgentDataAnalysisV2Result>();
            List<GetMD_AgentDataAnalysisV2Result> _ChartKPIBonusLst = new List<GetMD_AgentDataAnalysisV2Result>();
            List<GetMD_AgentDataAnalysisV2Result> _ChartKPIKPINewMarkerAgentLst = new List<GetMD_AgentDataAnalysisV2Result>();
            List<GetMD_AgentDataAnalysisV2Result> _ChartKPIRollingRatioLst = new List<GetMD_AgentDataAnalysisV2Result>();
            List<GetMD_AgentDataAnalysisV2Result> _ChartKPIMarkerRtnRatioLst = new List<GetMD_AgentDataAnalysisV2Result>();
            List<GetMD_AgentDataAnalysisV2Result> _ChartTotalAgentCntLst = new List<GetMD_AgentDataAnalysisV2Result>();
            List<GetMD_AgentDataAnalysisV2Result> _ChartActiveAgentCntLst = new List<GetMD_AgentDataAnalysisV2Result>();
            #endregion

            #region Loop List
            foreach (var item in SelectedTeamLst) {
                _ChartKPITotalLst.Add(new GetMD_AgentDataAnalysisV2Result() {
                    wGroupCode = item.wUsrRiD.ToString(), //Usrid
                    wGroupName = item.wUsrName,//Usrname
                    wGroupAmtHKD = item.wKPITotal ?? 0,//amount
                    wGroupType = "TeamMemberCompare"
                });

                _ChartOnDutyLst.Add(new GetMD_AgentDataAnalysisV2Result() {
                    wGroupCode = item.wUsrRiD.ToString(), //Usrid
                    wGroupName = item.wUsrName,//Usrname
                    wGroupAmtHKD = item.wKPIOnDuty ?? 0,//amount
                    wGroupType = "TeamMemberCompare"
                });

                _ChartKPIInPlaceLst.Add(new GetMD_AgentDataAnalysisV2Result() {
                    wGroupCode = item.wUsrRiD.ToString(), //Usrid
                    wGroupName = item.wUsrName,//Usrname
                    wGroupAmtHKD = item.wKPIInPlace ?? 0,//amount
                    wGroupType = "TeamMemberCompare"
                });

                _ChartBookingAgentRatioLst.Add(new GetMD_AgentDataAnalysisV2Result() {
                    wGroupCode = item.wUsrRiD.ToString(), //Usrid
                    wGroupName = item.wUsrName,//Usrname
                    wGroupAmtHKD = item.wKPIBookingAgentRatio ?? 0,//amount
                    wGroupType = "TeamMemberCompare"
                });

                _ChartKPIAreaLst.Add(new GetMD_AgentDataAnalysisV2Result() {
                    wGroupCode = item.wUsrRiD.ToString(), //Usrid
                    wGroupName = item.wUsrName,//Usrname
                    wGroupAmtHKD = item.wKPIArea ?? 0,//amount
                    wGroupType = "TeamMemberCompare"
                });

                _ChartKPIProductLst.Add(new GetMD_AgentDataAnalysisV2Result() {
                    wGroupCode = item.wUsrRiD.ToString(), //Usrid
                    wGroupName = item.wUsrName,//Usrname
                    wGroupAmtHKD = item.wKPIProduct ?? 0,//amount
                    wGroupType = "TeamMemberCompare"
                });

                _ChartKPIBonusLst.Add(new GetMD_AgentDataAnalysisV2Result() {
                    wGroupCode = item.wUsrRiD.ToString(), //Usrid
                    wGroupName = item.wUsrName,//Usrname
                    wGroupAmtHKD = item.wKPIProduct ?? 0,//amount
                    wGroupType = "TeamMemberCompare"
                });

                _ChartKPIKPINewMarkerAgentLst.Add(new GetMD_AgentDataAnalysisV2Result() {
                    wGroupCode = item.wUsrRiD.ToString(), //Usrid
                    wGroupName = item.wUsrName,//Usrname
                    wGroupAmtHKD = item.wKPIKPINewMarkerAgent ?? 0,//amount
                    wGroupType = "TeamMemberCompare"
                });

                _ChartKPIRollingRatioLst.Add(new GetMD_AgentDataAnalysisV2Result() {
                    wGroupCode = item.wUsrRiD.ToString(), //Usrid
                    wGroupName = item.wUsrName,//Usrname
                    wGroupAmtHKD = item.wKPIRollingRatio ?? 0,//amount
                    wGroupType = "TeamMemberCompare"
                });

                _ChartKPIMarkerRtnRatioLst.Add(new GetMD_AgentDataAnalysisV2Result() {
                    wGroupCode = item.wUsrRiD.ToString(), //Usrid
                    wGroupName = item.wUsrName,//Usrname
                    wGroupAmtHKD = item.wKPIMarkerRtnRatio ?? 0,//amount
                    wGroupType = "TeamMemberCompare"
                });

                _ChartTotalAgentCntLst.Add(new GetMD_AgentDataAnalysisV2Result() {
                    wGroupCode = item.wUsrRiD.ToString(), //Usrid
                    wGroupName = item.wUsrName,//Usrname
                    wGroupAmtHKD = item.wTotalAgentCnt ?? 0,//amount
                    wGroupType = "TeamMemberCompare"
                });

                _ChartActiveAgentCntLst.Add(new GetMD_AgentDataAnalysisV2Result() {
                    wGroupCode = item.wUsrRiD.ToString(), //Usrid
                    wGroupName = item.wUsrName,//Usrname
                    wGroupAmtHKD = item.wActiveAgentCnt ?? 0,//amount
                    wGroupType = "TeamMemberCompare"
                });



            }
            #endregion

            #region Set BarChart
            decimal? _KPITotalAvg = (SelectedTeamLst.Select(x => x.wKPITotal).Average() ?? 0);
            _ChartKPITotal.ChartVM = new UcChartXYStackedBarV2ViewModel();
            _ChartKPITotal.ChartVM.AxisXTitle = Lang.cent;
            _ChartKPITotal.ChartVM.AxisYTitle = "";
            _ChartKPITotal.ChartVM.ChartTitle = Lang.txtPerformanceRating;
            _ChartKPITotal.ChartVM.ColorOptList = MDChartTeamCompareColorOptLst.OperateOptionsColor;
            _ChartKPITotal.ChartVM.isShowConstantLine = (_KPITotalAvg > 0);
            _ChartKPITotal.ChartVM.ConstantLineValue = _ChartKPITotal.ChartVM.isShowConstantLine ? (_KPITotalAvg ?? 0) : 0;
            _ChartKPITotal.ChartVM.ConstantLineText = (_KPITotalAvg ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.cent;
            _ChartKPITotal.ChartVM.BarDataList = ChartDbUtil.GetXYBarDataList(_ChartKPITotalLst, MDChartGroupType.TeamMemberCompare);
            //_ChartKPITotal.ChartVM.ChartHeight = 300;
            //_ChartKPITotal.ChartVM.ChartWidth = 500;
            _ChartKPITotal.ChartVM.HorizontalBar = false;
            _ChartKPITotal.ChartName = "KPITotal";
            _ChartKPITotal.VisChart = true;

            decimal? _KPIOnDutyAvg = (SelectedTeamLst.Select(x => x.wKPIOnDuty).Average() ?? 0);
            _ChartOnDuty.ChartVM = new UcChartXYStackedBarV2ViewModel();
            _ChartOnDuty.ChartVM.AxisXTitle = Lang.cent;
            _ChartOnDuty.ChartVM.AxisYTitle = "";
            _ChartOnDuty.ChartVM.ChartTitle = Lang.wShareRate;
            _ChartOnDuty.ChartVM.ColorOptList = MDChartTeamCompareColorOptLst.CNYOptionsColor;
            _ChartOnDuty.ChartVM.isShowConstantLine = (_KPIOnDutyAvg > 0);
            _ChartOnDuty.ChartVM.ConstantLineValue = _ChartOnDuty.ChartVM.isShowConstantLine ? (_KPIOnDutyAvg ?? 0) : 0;
            _ChartOnDuty.ChartVM.ConstantLineText = (_KPIOnDutyAvg ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.cent;
            _ChartOnDuty.ChartVM.BarDataList = ChartDbUtil.GetXYBarDataList(_ChartOnDutyLst, MDChartGroupType.TeamMemberCompare);
            //_ChartOnDuty.ChartVM.ChartHeight = 300;
            //_ChartOnDuty.ChartVM.ChartWidth = 500;
            _ChartOnDuty.ChartVM.HorizontalBar = false;
            _ChartOnDuty.ChartName = "KPIOnDuty";
            _ChartOnDuty.VisChart = true;

            decimal? _KPIInPlaceAvg = (SelectedTeamLst.Select(x => x.wKPIInPlace).Average() ?? 0);
            _ChartKPIInPlace.ChartVM = new UcChartXYStackedBarV2ViewModel();
            _ChartKPIInPlace.ChartVM.AxisXTitle = Lang.cent;
            _ChartKPIInPlace.ChartVM.AxisYTitle = "";
            _ChartKPIInPlace.ChartVM.ChartTitle = Lang.txtNoOfDay;
            _ChartKPIInPlace.ChartVM.ColorOptList = MDChartTeamCompareColorOptLst.OverseaOptionsColor;
            _ChartKPIInPlace.ChartVM.isShowConstantLine = (_KPIInPlaceAvg > 0);
            _ChartKPIInPlace.ChartVM.ConstantLineValue = _ChartKPIInPlace.ChartVM.isShowConstantLine ? (_KPIInPlaceAvg ?? 0) : 0;
            _ChartKPIInPlace.ChartVM.ConstantLineText = (_KPIInPlaceAvg ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.cent;
            _ChartKPIInPlace.ChartVM.BarDataList = ChartDbUtil.GetXYBarDataList(_ChartKPIInPlaceLst, MDChartGroupType.TeamMemberCompare);
            _ChartKPIInPlace.ChartName = "KPIInPlace";
            //_ChartKPIInPlace.ChartVM.ChartHeight = 300;
            //_ChartKPIInPlace.ChartVM.ChartWidth = 500;
            _ChartKPIInPlace.ChartVM.HorizontalBar = false;
            _ChartKPIInPlace.VisChart = true;

            decimal? _KPIBookingAgentRatioAvg = (SelectedTeamLst.Select(x => x.wKPIBookingAgentRatio).Average() ?? 0);
            _ChartBookingAgentRatio.ChartVM = new UcChartXYStackedBarV2ViewModel();
            _ChartBookingAgentRatio.ChartVM.AxisXTitle = Lang.cent;
            _ChartBookingAgentRatio.ChartVM.AxisYTitle = "";
            _ChartBookingAgentRatio.ChartVM.ChartTitle = Lang.txtAppointment;
            _ChartBookingAgentRatio.ChartVM.ColorOptList = MDChartTeamCompareColorOptLst.ForeignOptionsColor;
            _ChartBookingAgentRatio.ChartVM.isShowConstantLine = (_KPIBookingAgentRatioAvg > 0);
            _ChartBookingAgentRatio.ChartVM.ConstantLineValue = _ChartBookingAgentRatio.ChartVM.isShowConstantLine ? (_KPIBookingAgentRatioAvg ?? 0) : 0;
            _ChartBookingAgentRatio.ChartVM.ConstantLineText = (_KPIBookingAgentRatioAvg ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.cent;
            _ChartBookingAgentRatio.ChartVM.BarDataList = ChartDbUtil.GetXYBarDataList(_ChartBookingAgentRatioLst, MDChartGroupType.TeamMemberCompare);
            _ChartBookingAgentRatio.ChartName = "KPIBookingAgentRatio";
            _ChartBookingAgentRatio.ChartVM.ChartHeight = 300;
            _ChartBookingAgentRatio.ChartVM.ChartWidth = 500;
            _ChartBookingAgentRatio.ChartVM.HorizontalBar = false;
            _ChartBookingAgentRatio.VisChart = true;

            decimal? _KPIAreaAvg = (SelectedTeamLst.Select(x => x.wKPIArea).Average() ?? 0);
            _ChartKPIArea.ChartVM = new UcChartXYStackedBarV2ViewModel();
            _ChartKPIArea.ChartVM.AxisXTitle = Lang.cent;
            _ChartKPIArea.ChartVM.AxisYTitle = "";
            _ChartKPIArea.ChartVM.ChartTitle = Lang.txtArea;
            _ChartKPIArea.ChartVM.ColorOptList = MDChartTeamCompareColorOptLst.CompOptionsColor;
            _ChartKPIArea.ChartVM.isShowConstantLine = (_KPIAreaAvg > 0);
            _ChartKPIArea.ChartVM.ConstantLineValue = _ChartKPIArea.ChartVM.isShowConstantLine ? (_KPIAreaAvg ?? 0) : 0;
            _ChartKPIArea.ChartVM.ConstantLineText = (_KPIAreaAvg ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.cent;
            _ChartKPIArea.ChartVM.BarDataList = ChartDbUtil.GetXYBarDataList(_ChartKPIAreaLst, MDChartGroupType.TeamMemberCompare);
            _ChartKPIArea.ChartName = "KPIArea";
            //_ChartKPIArea.ChartVM.ChartHeight = 300;
            //_ChartKPIArea.ChartVM.ChartWidth = 500;
            _ChartKPIArea.ChartVM.HorizontalBar = false;
            _ChartKPIArea.VisChart = true;

            decimal? _KPIProductAvg = (SelectedTeamLst.Select(x => x.wKPIProduct).Average() ?? 0);
            _ChartKPIProduct.ChartVM = new UcChartXYStackedBarV2ViewModel();
            _ChartKPIProduct.ChartVM.AxisXTitle = Lang.cent;
            _ChartKPIProduct.ChartVM.AxisYTitle = "";
            _ChartKPIProduct.ChartVM.ChartTitle = Lang.txtProduct;
            _ChartKPIProduct.ChartVM.ColorOptList = MDChartTeamCompareColorOptLst.RtnRatioOptionsColor;
            _ChartKPIProduct.ChartVM.isShowConstantLine = (_KPIProductAvg > 0);
            _ChartKPIProduct.ChartVM.ConstantLineValue = _ChartKPIProduct.ChartVM.isShowConstantLine ? (_KPIProductAvg ?? 0) : 0;
            _ChartKPIProduct.ChartVM.ConstantLineText = (_KPIProductAvg ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.cent;
            _ChartKPIProduct.ChartVM.BarDataList = ChartDbUtil.GetXYBarDataList(_ChartKPIProductLst, MDChartGroupType.TeamMemberCompare);
            _ChartKPIProduct.ChartName = "KPIProduct";
            //_ChartKPIProduct.ChartVM.ChartHeight = 300;
            //_ChartKPIProduct.ChartVM.ChartWidth = 500;
            _ChartKPIProduct.ChartVM.HorizontalBar = false;
            _ChartKPIProduct.VisChart = true;

            decimal? __KPIBonusAvg = (SelectedTeamLst.Select(x => x.wKPIBonus).Average() ?? 0);
            _ChartKPIBonus.ChartVM = new UcChartXYStackedBarV2ViewModel();
            _ChartKPIBonus.ChartVM.AxisXTitle = Lang.cent;
            _ChartKPIBonus.ChartVM.AxisYTitle = "";
            _ChartKPIBonus.ChartVM.ChartTitle = "Bouns";
            _ChartKPIBonus.ChartVM.ColorOptList = MDChartTeamCompareColorOptLst.RtnIOUOptionsColor;
            _ChartKPIBonus.ChartVM.isShowConstantLine = (__KPIBonusAvg > 0);
            _ChartKPIBonus.ChartVM.ConstantLineValue = _ChartKPIBonus.ChartVM.isShowConstantLine ? (__KPIBonusAvg ?? 0) : 0;
            _ChartKPIBonus.ChartVM.ConstantLineText = (__KPIBonusAvg ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.cent;
            _ChartKPIBonus.ChartVM.BarDataList = ChartDbUtil.GetXYBarDataList(_ChartKPIBonusLst, MDChartGroupType.TeamMemberCompare);
            _ChartKPIBonus.ChartName = "KPIBonus";
            //_ChartKPIBonus.ChartVM.ChartHeight = 300;
            //_ChartKPIBonus.ChartVM.ChartWidth = 500;
            _ChartKPIBonus.ChartVM.HorizontalBar = false;
            _ChartKPIBonus.VisChart = true;

            decimal? KPIKPINewMarkerAgentAvg = (SelectedTeamLst.Select(x => x.wKPIKPINewMarkerAgent).Average() ?? 0);
            _ChartKPIKPINewMarkerAgent.ChartVM = new UcChartXYStackedBarV2ViewModel();
            _ChartKPIKPINewMarkerAgent.ChartVM.AxisXTitle = Lang.cent;
            _ChartKPIKPINewMarkerAgent.ChartVM.AxisYTitle = "";
            _ChartKPIKPINewMarkerAgent.ChartVM.ChartTitle = Lang.txtNewCredit;
            _ChartKPIKPINewMarkerAgent.ChartVM.ColorOptList = MDChartTeamCompareColorOptLst.RollMuliOptionsColor;
            _ChartKPIKPINewMarkerAgent.ChartVM.isShowConstantLine = (KPIKPINewMarkerAgentAvg > 0);
            _ChartKPIKPINewMarkerAgent.ChartVM.ConstantLineValue = _ChartKPIKPINewMarkerAgent.ChartVM.isShowConstantLine ? (KPIKPINewMarkerAgentAvg ?? 0) : 0;
            _ChartKPIKPINewMarkerAgent.ChartVM.ConstantLineText = (KPIKPINewMarkerAgentAvg ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.cent;
            _ChartKPIKPINewMarkerAgent.ChartVM.BarDataList = ChartDbUtil.GetXYBarDataList(_ChartKPIKPINewMarkerAgentLst, MDChartGroupType.TeamMemberCompare);
            _ChartKPIKPINewMarkerAgent.ChartName = "KPIKPINewMarkerAgent";
            //_ChartKPIKPINewMarkerAgent.ChartVM.ChartHeight = 300;
            //_ChartKPIKPINewMarkerAgent.ChartVM.ChartWidth = 500;
            _ChartKPIKPINewMarkerAgent.ChartVM.HorizontalBar = false;
            _ChartKPIKPINewMarkerAgent.VisChart = true;

            decimal? KPIRollingRatioAvg = (SelectedTeamLst.Select(x => x.wKPIRollingRatio).Average() ?? 0);
            _ChartKPIRollingRatio.ChartVM = new UcChartXYStackedBarV2ViewModel();
            _ChartKPIRollingRatio.ChartVM.AxisXTitle = Lang.cent;
            _ChartKPIRollingRatio.ChartVM.AxisYTitle = "";
            _ChartKPIRollingRatio.ChartVM.ChartTitle = Lang.txttmpRollingMultiple;
            _ChartKPIRollingRatio.ChartVM.ColorOptList = MDChartTeamCompareColorOptLst.BookingOptionsColor;
            _ChartKPIRollingRatio.ChartVM.isShowConstantLine = (KPIRollingRatioAvg > 0);
            _ChartKPIRollingRatio.ChartVM.ConstantLineValue = _ChartKPIRollingRatio.ChartVM.isShowConstantLine ? (KPIRollingRatioAvg ?? 0) : 0;
            _ChartKPIRollingRatio.ChartVM.ConstantLineText = (KPIRollingRatioAvg ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.cent;
            _ChartKPIRollingRatio.ChartVM.BarDataList = ChartDbUtil.GetXYBarDataList(_ChartKPIRollingRatioLst, MDChartGroupType.TeamMemberCompare);
            _ChartKPIRollingRatio.ChartName = "KPIRollingRatio";
            //_ChartKPIRollingRatio.ChartVM.ChartHeight = 300;
            //_ChartKPIRollingRatio.ChartVM.ChartWidth = 500;
            _ChartKPIRollingRatio.ChartVM.HorizontalBar = false;
            _ChartKPIRollingRatio.VisChart = true;

            decimal? KPIMarkerRtnRatioAvg = (SelectedTeamLst.Select(x => x.wKPIMarkerRtnRatio).Average() ?? 0);
            _ChartKPIMarkerRtnRatio.ChartVM = new UcChartXYStackedBarV2ViewModel();
            _ChartKPIMarkerRtnRatio.ChartVM.AxisXTitle = Lang.cent;
            _ChartKPIMarkerRtnRatio.ChartVM.AxisYTitle = "";
            _ChartKPIMarkerRtnRatio.ChartVM.ChartTitle = Lang.txtMarkerRtnRatio;
            _ChartKPIMarkerRtnRatio.ChartVM.ColorOptList = MDChartTeamCompareColorOptLst.Other1OptionsColor;
            _ChartKPIMarkerRtnRatio.ChartVM.isShowConstantLine = (KPIMarkerRtnRatioAvg > 0);
            _ChartKPIMarkerRtnRatio.ChartVM.ConstantLineValue = _ChartKPIMarkerRtnRatio.ChartVM.isShowConstantLine ? (KPIMarkerRtnRatioAvg ?? 0) : 0;
            _ChartKPIMarkerRtnRatio.ChartVM.ConstantLineText = (KPIMarkerRtnRatioAvg ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.cent;
            _ChartKPIMarkerRtnRatio.ChartVM.BarDataList = ChartDbUtil.GetXYBarDataList(_ChartKPIMarkerRtnRatioLst, MDChartGroupType.TeamMemberCompare);
            _ChartKPIMarkerRtnRatio.ChartName = "KPIMarkerRtnRatio";
            //_ChartKPIMarkerRtnRatio.ChartVM.ChartHeight = 300;
            //_ChartKPIMarkerRtnRatio.ChartVM.ChartWidth = 500;
            _ChartKPIMarkerRtnRatio.ChartVM.HorizontalBar = false;
            _ChartKPIMarkerRtnRatio.VisChart = true;

            decimal? wTotalAgentCntAvg = Convert.ToDecimal((SelectedTeamLst.Select(x => x.wTotalAgentCnt).Average() ?? 0));
            _ChartTotalAgentCnt.ChartVM = new UcChartXYStackedBarV2ViewModel();
            _ChartTotalAgentCnt.ChartVM.AxisXTitle = Lang.global_txtAgent;
            _ChartTotalAgentCnt.ChartVM.AxisYTitle = "";
            _ChartTotalAgentCnt.ChartVM.ChartTitle = Lang.txtTotalAgentCnt;
            _ChartTotalAgentCnt.ChartVM.ColorOptList = MDChartTeamCompareColorOptLst.Other2OptionsColor;
            _ChartTotalAgentCnt.ChartVM.isShowConstantLine = (wTotalAgentCntAvg > 0);
            _ChartTotalAgentCnt.ChartVM.ConstantLineValue = _ChartTotalAgentCnt.ChartVM.isShowConstantLine ? (wTotalAgentCntAvg ?? 0) : 0;
            _ChartTotalAgentCnt.ChartVM.ConstantLineText = (wTotalAgentCntAvg ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.global_txtAgent;
            _ChartTotalAgentCnt.ChartVM.BarDataList = ChartDbUtil.GetXYBarDataList(_ChartTotalAgentCntLst, MDChartGroupType.TeamMemberCompare);
            _ChartTotalAgentCnt.ChartName = "TotalAgentCnt";
            //_ChartTotalAgentCnt.ChartVM.ChartHeight = 300;
            //_ChartTotalAgentCnt.ChartVM.ChartWidth = 500;
            _ChartTotalAgentCnt.ChartVM.HorizontalBar = false;
            _ChartTotalAgentCnt.VisChart = true;

            decimal? ActiveAgentCntAvg = Convert.ToDecimal((SelectedTeamLst.Select(x => x.wActiveAgentCnt).Average() ?? 0));
            _ChartActiveAgentCnt.ChartVM = new UcChartXYStackedBarV2ViewModel();
            _ChartActiveAgentCnt.ChartVM.AxisXTitle = Lang.global_txtAgent;
            _ChartActiveAgentCnt.ChartVM.AxisYTitle = "";
            _ChartActiveAgentCnt.ChartVM.ChartTitle = Lang.txtActiveAccountCnt;
            _ChartActiveAgentCnt.ChartVM.ColorOptList = MDChartTeamCompareColorOptLst.Other3OptionsColor;
            _ChartActiveAgentCnt.ChartVM.isShowConstantLine = (ActiveAgentCntAvg > 0);
            _ChartActiveAgentCnt.ChartVM.ConstantLineValue = _ChartActiveAgentCnt.ChartVM.isShowConstantLine ? (ActiveAgentCntAvg ?? 0) : 0;
            _ChartActiveAgentCnt.ChartVM.ConstantLineText = (ActiveAgentCntAvg ?? 0).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.global_txtAgent;
            _ChartActiveAgentCnt.ChartVM.BarDataList = ChartDbUtil.GetXYBarDataList(_ChartActiveAgentCntLst, MDChartGroupType.TeamMemberCompare);
            _ChartActiveAgentCnt.ChartName = "ActiveAgentCnt";
            //_ChartActiveAgentCnt.ChartVM.ChartHeight = 300;
            //_ChartActiveAgentCnt.ChartVM.ChartWidth = 500;
            _ChartActiveAgentCnt.ChartVM.HorizontalBar = false;
            _ChartActiveAgentCnt.VisChart = true;

            #endregion

            _RtnLst.Add(_ChartKPITotal);
            _RtnLst.Add(_ChartOnDuty);
            _RtnLst.Add(_ChartKPIInPlace);
            _RtnLst.Add(_ChartBookingAgentRatio);
            _RtnLst.Add(_ChartKPIArea);
            _RtnLst.Add(_ChartKPIProduct);
            _RtnLst.Add(_ChartKPIBonus);
            _RtnLst.Add(_ChartKPIKPINewMarkerAgent);
            _RtnLst.Add(_ChartKPIRollingRatio);
            _RtnLst.Add(_ChartKPIMarkerRtnRatio);
            _RtnLst.Add(_ChartTotalAgentCnt);
            _RtnLst.Add(_ChartActiveAgentCnt);

            this.BarChartLst = _RtnLst;
        }



        private void LoadRegisterData() {
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
        }

        private void OnCreatePageFromChart(ChartDisplayModelMessage _message) {
            //int a = 0;
            //if (this.IOURtnRatioDataLst != null && IOURtnRatioDataLst.Count > 0 && int.TryParse(_message.wGroupTypeCode, out a))
            //  LoadPieCharList(IOURtnRatioDataLst.Where(x => x.wYearMth == _message.wGroupTypeCode).FirstOrDefault());
        }



    }

}

