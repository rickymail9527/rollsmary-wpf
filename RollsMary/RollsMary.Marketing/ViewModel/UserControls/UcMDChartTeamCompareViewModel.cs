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
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Marketing.ViewModel.UserControls {
    public class UcMDChartTeamCompareViewModel : ViewModelBase {
        public override void Cleanup() {

            if (BarChartLst != null) {
                BarChartLst = null;
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcMDChartIOURtnRatioViewModel>(TypeKey);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
        }

        private MarketingRepository __repository = new MarketingRepository();

        private GetMD_AgentDataAnalysis_V2Rt __request;



        private List<GetMD_AgentDataAnalysisV2Result> _GetMD_AgentDataAnalysisV2Lst;
        public List<GetMD_AgentDataAnalysisV2Result> GetMD_AgentDataAnalysisV2Lst {
            get { return _GetMD_AgentDataAnalysisV2Lst; }
            set { Set(() => GetMD_AgentDataAnalysisV2Lst, ref _GetMD_AgentDataAnalysisV2Lst, value); }
        }


        private List<GetMD_AgentDataAnalysis_V2_TeamCompareResult> __TeamCompareDataLst;
        public List<GetMD_AgentDataAnalysis_V2_TeamCompareResult> TeamCompareDataLst {
            get { return __TeamCompareDataLst; }
            set { Set(() => TeamCompareDataLst, ref __TeamCompareDataLst, value); }
        }

        private List<GetMDTeamList_MDD_V2Result> __SelectedTeamLst;
        public List<GetMDTeamList_MDD_V2Result> SelectedTeamLst {
            get { return __SelectedTeamLst; }
            set { Set(() => SelectedTeamLst, ref __SelectedTeamLst, value); }
        }


        private List<BarChartVM> _BarChartLst;
        public List<BarChartVM> BarChartLst {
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
            LoadTeamCompare();
        }

        public void SetRequest(long pUsrRid, string pYearMth, string pLineGrp, string pRole, long pTeamRID, List<GetMDTeamList_MDD_V2Result> pList) {
            __request = new GetMD_AgentDataAnalysis_V2Rt() {
                pUsrRid = pUsrRid,
                pYearMonth = pYearMth,
                pLineGrp = pLineGrp,
                pRole = pRole,
                pTeamRID = pTeamRID

            };

            SelectedTeamLst = pList;
        }

        private async void LoadTeamCompare() {
            if (__request == null)
                return;

            try {
                IsBusy = true;
                this.BarChartLst = new List<BarChartVM>();

                if (this.TeamCompareDataLst == null || this.TeamCompareDataLst.Count == 0) {
                    GetMD_AgentDataAnalysis_V2_TeamCompareRp _u = await __repository.GetMD_AgentDataAnalysis_V2_TeamCompareAsync(new GetMD_AgentDataAnalysis_V2Rt {
                        pLineGrp = __request.pLineGrp,
                        pRole = __request.pRole,
                        pTeamRID = __request.pTeamRID,
                        pUsrRid = __request.pUsrRid,
                        pYearMonth = __request.pYearMonth
                    });

                    if (_u.msg == "OK" && _u.wLst != null) {
                        TeamCompareDataLst = _u.wLst.ToList();


                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + _u.msg);
                    }

                }

                if (this.TeamCompareDataLst != null && this.TeamCompareDataLst.Count > 0 && this.SelectedTeamLst != null && this.SelectedTeamLst.Count > 0) {

                    List<long?> _teamList = new List<long?>();
                    foreach (var item in this.SelectedTeamLst.Select(x => x.wTeamRID)) {
                        _teamList.Add(item);
                    }

                    LoadBarCharList(TeamCompareDataLst.Where(x => _teamList.Contains(x.wTeamRID)).ToList());
                }



            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }


        private void LoadBarCharList(List<GetMD_AgentDataAnalysis_V2_TeamCompareResult> pList) {
            #region Properities
            List<BarChartVM> _RtnLst = new List<BarChartVM>();
            BarChartVM OperateRollingChart = new BarChartVM();
            BarChartVM CNYRollingChart = new BarChartVM();
            BarChartVM OverSeaRollingChart = new BarChartVM();
            BarChartVM ForeignRollingChart = new BarChartVM();
            BarChartVM CompRollingChart = new BarChartVM();
            BarChartVM RtnRatioChart = new BarChartVM();
            BarChartVM IOURtnRatioChart = new BarChartVM();
            BarChartVM RollingMultiChart = new BarChartVM();
            BarChartVM BookingRatioChart = new BarChartVM();




            List<GetMD_AgentDataAnalysisV2Result> _OperateRollingLst = new List<GetMD_AgentDataAnalysisV2Result>();
            List<GetMD_AgentDataAnalysisV2Result> _CNYRollingLst = new List<GetMD_AgentDataAnalysisV2Result>();
            List<GetMD_AgentDataAnalysisV2Result> _OverSeaRollingLst = new List<GetMD_AgentDataAnalysisV2Result>();
            List<GetMD_AgentDataAnalysisV2Result> _ForeignRollingLst = new List<GetMD_AgentDataAnalysisV2Result>();
            List<GetMD_AgentDataAnalysisV2Result> _CompRollingLst = new List<GetMD_AgentDataAnalysisV2Result>();
            List<GetMD_AgentDataAnalysisV2Result> _RtnRatioLst = new List<GetMD_AgentDataAnalysisV2Result>();
            List<GetMD_AgentDataAnalysisV2Result> _IOURtnRatioLst = new List<GetMD_AgentDataAnalysisV2Result>();
            List<GetMD_AgentDataAnalysisV2Result> _RollingMultiLst = new List<GetMD_AgentDataAnalysisV2Result>();
            List<GetMD_AgentDataAnalysisV2Result> _BookingRatioiLst = new List<GetMD_AgentDataAnalysisV2Result>();
            #endregion

            #region Loop Data
            //foreach team
            foreach (var item in pList) {

                bool IsAgent = (item.wGroupID == "AGENT");

                _OperateRollingLst.Add(new GetMD_AgentDataAnalysisV2Result() {
                    wGroupCode = item.wTeamRID.ToString(), //teamid
                    wGroupName = item.wTeamName,//teamname
                    wGroupAmtHKD = item.wRollingOperate ?? 0,//amount
                    wGroupType = "TeamCompare"
                });

                _CNYRollingLst.Add(new GetMD_AgentDataAnalysisV2Result() {
                    wGroupCode = item.wTeamRID.ToString(), //teamid
                    wGroupName = item.wTeamName,//teamname
                    wGroupAmtHKD = item.wRollingCNY ?? 0,//amount
                    wGroupType = "TeamCompare"
                });

                _OverSeaRollingLst.Add(new GetMD_AgentDataAnalysisV2Result() {
                    wGroupCode = item.wTeamRID.ToString(), //teamid
                    wGroupName = item.wTeamName,//teamname
                    wGroupAmtHKD = item.wRollingHKD_OS ?? 0,//amount
                    wGroupType = "TeamCompare"
                });

                _ForeignRollingLst.Add(new GetMD_AgentDataAnalysisV2Result() {
                    wGroupCode = item.wTeamRID.ToString(), //teamid
                    wGroupName = item.wTeamName,//teamname
                    wGroupAmtHKD = item.wRollingForeign ?? 0,//amount
                    wGroupType = "TeamCompare"
                });

                _CompRollingLst.Add(new GetMD_AgentDataAnalysisV2Result() {
                    wGroupCode = item.wTeamRID.ToString(), //teamid
                    wGroupName = item.wTeamName,//teamname
                    wGroupAmtHKD = item.wRollingHKD ?? 0,//amount
                    wGroupType = "TeamCompare"
                });

                _RtnRatioLst.Add(new GetMD_AgentDataAnalysisV2Result() {
                    wGroupCode = item.wTeamRID.ToString(), //teamid
                    wGroupName = item.wTeamName,//teamname
                    wGroupAmtHKD = item.wRtnRatio ?? 0,//amount
                    wGroupType = "TeamCompareRatio"
                });

                _IOURtnRatioLst.Add(new GetMD_AgentDataAnalysisV2Result() {
                    wGroupCode = item.wTeamRID.ToString(), //teamid
                    wGroupName = item.wTeamName,//teamname
                    wGroupAmtHKD = item.wIOURtnRatio ?? 0,//amount
                    wGroupType = "TeamCompareRatio"
                });

                _RollingMultiLst.Add(new GetMD_AgentDataAnalysisV2Result() {
                    wGroupCode = item.wTeamRID.ToString(), //teamid
                    wGroupName = item.wTeamName,//teamname
                    wGroupAmtHKD = item.wRollingRatio ?? 0,//amount
                    wGroupType = "TeamCompareRatio"
                });

                _BookingRatioiLst.Add(new GetMD_AgentDataAnalysisV2Result() {
                    wGroupCode = item.wTeamRID.ToString(), //teamid
                    wGroupName = item.wTeamName,//teamname
                    wGroupAmtHKD = item.wBookingRatio ?? 0,//amount
                    wGroupType = "TeamCompareRatio"
                });


            }
            #endregion

            #region Set BarChart
            OperateRollingChart.ChartVM = new UcChartXYStackedBarV2ViewModel();
            OperateRollingChart.ChartVM.AxisXTitle = Lang.txt10M;
            OperateRollingChart.ChartVM.AxisYTitle = "";
            OperateRollingChart.ChartVM.ChartTitle = Lang.txtRollingOperate;
            OperateRollingChart.ChartVM.ColorOptList = MDChartTeamCompareColorOptLst.OperateOptionsColor;
            OperateRollingChart.ChartVM.isShowConstantLine = ((pList.Where(x => x.wGroupID == "PLAYER").Select(x => x.wOPERATE_ROLLING_RATIO_TARGET).FirstOrDefault() ?? 0) > 0);
            OperateRollingChart.ChartVM.isShowConstant2Line = ((pList.Where(x => x.wGroupID == "AGENT").Select(x => x.wOPERATE_ROLLING_RATIO_TARGET).FirstOrDefault() ?? 0) > 0);
            OperateRollingChart.ChartVM.ConstantLineValue = OperateRollingChart.ChartVM.isShowConstantLine ? (pList.Where(x => x.wGroupID == "PLAYER").FirstOrDefault().wOPERATE_ROLLING_RATIO_TARGET ?? 0) / 100000000 : 0;
            OperateRollingChart.ChartVM.ConstantLine2Value = OperateRollingChart.ChartVM.isShowConstant2Line ? (pList.Where(x => x.wGroupID == "AGENT").FirstOrDefault().wOPERATE_ROLLING_RATIO_TARGET ?? 0) / 100000000 : 0;
            OperateRollingChart.ChartVM.ConstantLineText = Lang.txtTeamTargetType_Player_Team + Lang.txtTarget + OperateRollingChart.ChartVM.ConstantLineValue.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.txt10M;
            OperateRollingChart.ChartVM.ConstantLine2Text = Lang.txtTeamTargetType_Agent_Team + Lang.txtTarget + OperateRollingChart.ChartVM.ConstantLine2Value.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.txt10M;
            OperateRollingChart.ChartVM.BarDataList = ChartDbUtil.GetXYBarDataList(_OperateRollingLst, MDChartGroupType.TeamCompare);


            CNYRollingChart.ChartVM = new UcChartXYStackedBarV2ViewModel();
            CNYRollingChart.ChartVM.AxisXTitle = Lang.txt10M;
            CNYRollingChart.ChartVM.AxisYTitle = "";
            CNYRollingChart.ChartVM.ChartTitle = Lang.txtCNYRolling;
            CNYRollingChart.ChartVM.ColorOptList = MDChartTeamCompareColorOptLst.CNYOptionsColor;
            CNYRollingChart.ChartVM.isShowConstantLine = ((pList.Where(x => x.wGroupID == "PLAYER").Select(x => x.wCNY_ROLLING_RATIO_TARGET).FirstOrDefault() ?? 0) > 0);
            CNYRollingChart.ChartVM.isShowConstant2Line = ((pList.Where(x => x.wGroupID == "AGENT").Select(x => x.wCNY_ROLLING_RATIO_TARGET).FirstOrDefault() ?? 0) > 0);
            CNYRollingChart.ChartVM.ConstantLineValue = CNYRollingChart.ChartVM.isShowConstantLine ? pList.Where(x => x.wGroupID == "PLAYER").FirstOrDefault().wCNY_ROLLING_RATIO_TARGET / 100000000 ?? 0 : 0;
            CNYRollingChart.ChartVM.ConstantLine2Value = CNYRollingChart.ChartVM.isShowConstant2Line ? pList.Where(x => x.wGroupID == "AGENT").FirstOrDefault().wCNY_ROLLING_RATIO_TARGET / 100000000 ?? 0 : 0;
            CNYRollingChart.ChartVM.ConstantLineText = Lang.txtTeamTargetType_Player_Team + Lang.txtTarget + CNYRollingChart.ChartVM.ConstantLineValue.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.txt10M;
            CNYRollingChart.ChartVM.ConstantLine2Text = Lang.txtTeamTargetType_Agent_Team + Lang.txtTarget + CNYRollingChart.ChartVM.ConstantLine2Value.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.txt10M;
            CNYRollingChart.ChartVM.BarDataList = ChartDbUtil.GetXYBarDataList(_CNYRollingLst, MDChartGroupType.TeamCompare);

            OverSeaRollingChart.ChartVM = new UcChartXYStackedBarV2ViewModel();
            OverSeaRollingChart.ChartVM.AxisXTitle = Lang.txt10M;
            OverSeaRollingChart.ChartVM.AxisYTitle = "";
            OverSeaRollingChart.ChartVM.ChartTitle = Lang.txtTotalOverSeaRolling;
            OverSeaRollingChart.ChartVM.ColorOptList = MDChartTeamCompareColorOptLst.OverseaOptionsColor;
            OverSeaRollingChart.ChartVM.isShowConstantLine = ((pList.Where(x => x.wGroupID == "PLAYER").Select(x => x.wOVERSEA_ROLLING_RATIO_TARGET).FirstOrDefault() ?? 0) > 0);
            OverSeaRollingChart.ChartVM.isShowConstant2Line = ((pList.Where(x => x.wGroupID == "AGENT").Select(x => x.wOVERSEA_ROLLING_RATIO_TARGET).FirstOrDefault() ?? 0) > 0);
            OverSeaRollingChart.ChartVM.ConstantLineValue = OverSeaRollingChart.ChartVM.isShowConstantLine ? pList.Where(x => x.wGroupID == "PLAYER").FirstOrDefault().wOVERSEA_ROLLING_RATIO_TARGET / 100000000 ?? 0 : 0;
            OverSeaRollingChart.ChartVM.ConstantLine2Value = OverSeaRollingChart.ChartVM.isShowConstant2Line ? pList.Where(x => x.wGroupID == "AGENT").FirstOrDefault().wOVERSEA_ROLLING_RATIO_TARGET / 100000000 ?? 0 : 0;
            OverSeaRollingChart.ChartVM.ConstantLineText = Lang.txtTeamTargetType_Player_Team + Lang.txtTarget + OverSeaRollingChart.ChartVM.ConstantLineValue.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.txt10M;
            OverSeaRollingChart.ChartVM.ConstantLine2Text = Lang.txtTeamTargetType_Agent_Team + Lang.txtTarget + OverSeaRollingChart.ChartVM.ConstantLine2Value.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.txt10M;
            OverSeaRollingChart.ChartVM.BarDataList = ChartDbUtil.GetXYBarDataList(_OverSeaRollingLst, MDChartGroupType.TeamCompare);

            ForeignRollingChart.ChartVM = new UcChartXYStackedBarV2ViewModel();
            ForeignRollingChart.ChartVM.AxisXTitle = Lang.txt10M;
            ForeignRollingChart.ChartVM.AxisYTitle = "";
            ForeignRollingChart.ChartVM.ChartTitle = Lang.txtRollingForeign;
            ForeignRollingChart.ChartVM.ColorOptList = MDChartTeamCompareColorOptLst.ForeignOptionsColor;
            ForeignRollingChart.ChartVM.isShowConstantLine = ((pList.Where(x => x.wGroupID == "PLAYER").Select(x => x.wFOREIGN_ROLLING_RATIO_TARGET).FirstOrDefault() ?? 0) > 0);
            ForeignRollingChart.ChartVM.isShowConstant2Line = ((pList.Where(x => x.wGroupID == "AGENT").Select(x => x.wFOREIGN_ROLLING_RATIO_TARGET).FirstOrDefault() ?? 0) > 0);
            ForeignRollingChart.ChartVM.ConstantLineValue = ForeignRollingChart.ChartVM.isShowConstantLine ? pList.Where(x => x.wGroupID == "PLAYER").FirstOrDefault().wFOREIGN_ROLLING_RATIO_TARGET / 100000000 ?? 0 : 0;
            ForeignRollingChart.ChartVM.ConstantLine2Value = ForeignRollingChart.ChartVM.isShowConstant2Line ? pList.Where(x => x.wGroupID == "AGENT").FirstOrDefault().wFOREIGN_ROLLING_RATIO_TARGET / 100000000 ?? 0 : 0;
            ForeignRollingChart.ChartVM.ConstantLineText = Lang.txtTeamTargetType_Player_Team + Lang.txtTarget + ForeignRollingChart.ChartVM.ConstantLineValue.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.txt10M;
            ForeignRollingChart.ChartVM.ConstantLine2Text = Lang.txtTeamTargetType_Agent_Team + Lang.txtTarget + ForeignRollingChart.ChartVM.ConstantLine2Value.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.txt10M;
            ForeignRollingChart.ChartVM.BarDataList = ChartDbUtil.GetXYBarDataList(_ForeignRollingLst, MDChartGroupType.TeamCompare);

            CompRollingChart.ChartVM = new UcChartXYStackedBarV2ViewModel();
            CompRollingChart.ChartVM.AxisXTitle = Lang.txt10M;
            CompRollingChart.ChartVM.AxisYTitle = "";
            CompRollingChart.ChartVM.ChartTitle = Lang.txtTeamTargetType_TotalRolling;
            CompRollingChart.ChartVM.ColorOptList = MDChartTeamCompareColorOptLst.CompOptionsColor;
            CompRollingChart.ChartVM.isShowConstantLine = ((pList.Where(x => x.wGroupID == "PLAYER").Select(x => x.wGROUP_TTL_ROLLING_RATIO_TARGET).FirstOrDefault() ?? 0) > 0);
            CompRollingChart.ChartVM.isShowConstant2Line = ((pList.Where(x => x.wGroupID == "AGENT").Select(x => x.wGROUP_TTL_ROLLING_RATIO_TARGET).FirstOrDefault() ?? 0) > 0);
            CompRollingChart.ChartVM.ConstantLineValue = CompRollingChart.ChartVM.isShowConstantLine ? pList.Where(x => x.wGroupID == "PLAYER").FirstOrDefault().wGROUP_TTL_ROLLING_RATIO_TARGET ?? 0 : 0;
            CompRollingChart.ChartVM.ConstantLine2Value = CompRollingChart.ChartVM.isShowConstant2Line ? pList.Where(x => x.wGroupID == "AGENT").FirstOrDefault().wGROUP_TTL_ROLLING_RATIO_TARGET ?? 0 : 0;
            CompRollingChart.ChartVM.ConstantLineText = Lang.txtTeamTargetType_Player_Team + Lang.txtTarget + CompRollingChart.ChartVM.ConstantLineValue.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.txt10M;
            CompRollingChart.ChartVM.ConstantLine2Text = Lang.txtTeamTargetType_Agent_Team + Lang.txtTarget + CompRollingChart.ChartVM.ConstantLine2Value.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + Lang.txt10M;
            CompRollingChart.ChartVM.BarDataList = ChartDbUtil.GetXYBarDataList(_CompRollingLst, MDChartGroupType.TeamCompare);

            RtnRatioChart.ChartVM = new UcChartXYStackedBarV2ViewModel();
            RtnRatioChart.ChartVM.ChartTitle = Lang.txtRetentionRatio;
            RtnRatioChart.ChartVM.AxisXTitle = "(%)";
            RtnRatioChart.ChartVM.AxisYTitle = "";
            RtnRatioChart.ChartVM.ColorOptList = MDChartTeamCompareColorOptLst.RtnRatioOptionsColor;
            RtnRatioChart.ChartVM.isShowConstantLine = ((pList.Where(x => x.wGroupID == "PLAYER").Select(x => x.wRETENTION_RATIO_TARGET).FirstOrDefault() ?? 0) > 0);
            RtnRatioChart.ChartVM.isShowConstant2Line = ((pList.Where(x => x.wGroupID == "AGENT").Select(x => x.wRETENTION_RATIO_TARGET).FirstOrDefault() ?? 0) > 0);
            RtnRatioChart.ChartVM.ConstantLineValue = RtnRatioChart.ChartVM.isShowConstantLine ? pList.Where(x => x.wGroupID == "PLAYER").FirstOrDefault().wRETENTION_RATIO_TARGET ?? 0 : 0;
            RtnRatioChart.ChartVM.ConstantLine2Value = RtnRatioChart.ChartVM.isShowConstantLine ? pList.Where(x => x.wGroupID == "AGENT").FirstOrDefault().wRETENTION_RATIO_TARGET ?? 0 : 0;
            RtnRatioChart.ChartVM.ConstantLineText = Lang.txtTeamTargetType_Player_Team + Lang.txtTarget + RtnRatioChart.ChartVM.ConstantLineValue.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + "%";
            RtnRatioChart.ChartVM.ConstantLine2Text = Lang.txtTeamTargetType_Agent_Team + Lang.txtTarget + RtnRatioChart.ChartVM.ConstantLine2Value.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + "%";
            RtnRatioChart.ChartVM.BarDataList = ChartDbUtil.GetXYBarDataList(_RtnRatioLst, MDChartGroupType.TeamCompareRatio);

            IOURtnRatioChart.ChartVM = new UcChartXYStackedBarV2ViewModel();
            IOURtnRatioChart.ChartVM.ChartTitle = Lang.txtMarkerRtnRatio;
            IOURtnRatioChart.ChartVM.AxisXTitle = "(%)";
            IOURtnRatioChart.ChartVM.AxisYTitle = "";
            IOURtnRatioChart.ChartVM.ColorOptList = MDChartTeamCompareColorOptLst.RtnIOUOptionsColor;
            IOURtnRatioChart.ChartVM.isShowConstantLine = ((pList.Where(x => x.wGroupID == "PLAYER").Select(x => x.wMARKER_RTN_RATIO_TARGET).FirstOrDefault() ?? 0) > 0);
            IOURtnRatioChart.ChartVM.isShowConstant2Line = ((pList.Where(x => x.wGroupID == "AGENT").Select(x => x.wMARKER_RTN_RATIO_TARGET).FirstOrDefault() ?? 0) > 0);
            IOURtnRatioChart.ChartVM.ConstantLineValue = IOURtnRatioChart.ChartVM.isShowConstantLine ? pList.Where(x => x.wGroupID == "PLAYER").FirstOrDefault().wMARKER_RTN_RATIO_TARGET ?? 0 : 0;
            IOURtnRatioChart.ChartVM.ConstantLine2Value = IOURtnRatioChart.ChartVM.isShowConstant2Line ? pList.Where(x => x.wGroupID == "AGENT").FirstOrDefault().wMARKER_RTN_RATIO_TARGET ?? 0 : 0;
            IOURtnRatioChart.ChartVM.ConstantLineText = Lang.txtTeamTargetType_Player_Team + Lang.txtTarget + IOURtnRatioChart.ChartVM.ConstantLineValue.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + "%";
            IOURtnRatioChart.ChartVM.ConstantLine2Text = Lang.txtTeamTargetType_Agent_Team + Lang.txtTarget + IOURtnRatioChart.ChartVM.ConstantLine2Value.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + "%";
            IOURtnRatioChart.ChartVM.BarDataList = ChartDbUtil.GetXYBarDataList(_IOURtnRatioLst, MDChartGroupType.TeamCompareRatio);

            RollingMultiChart.ChartVM = new UcChartXYStackedBarV2ViewModel();
            RollingMultiChart.ChartVM.AxisXTitle = "(%)";
            RollingMultiChart.ChartVM.AxisYTitle = "";
            RollingMultiChart.ChartVM.ChartTitle = Lang.txtForeignExtraRollTime;
            RollingMultiChart.ChartVM.ColorOptList = MDChartTeamCompareColorOptLst.RollMuliOptionsColor;
            RollingMultiChart.ChartVM.isShowConstantLine = ((pList.Where(x => x.wGroupID == "PLAYER").Select(x => x.wCREDIT_ROLLING_RATIO_TARGET).FirstOrDefault() ?? 0) > 0);
            RollingMultiChart.ChartVM.isShowConstant2Line = ((pList.Where(x => x.wGroupID == "AGENT").Select(x => x.wCREDIT_ROLLING_RATIO_TARGET).FirstOrDefault() ?? 0) > 0);
            RollingMultiChart.ChartVM.ConstantLineValue = RollingMultiChart.ChartVM.isShowConstantLine ? pList.Where(x => x.wGroupID == "PLAYER").FirstOrDefault().wCREDIT_ROLLING_RATIO_TARGET ?? 0 : 0;
            RollingMultiChart.ChartVM.ConstantLine2Value = RollingMultiChart.ChartVM.isShowConstant2Line ? pList.Where(x => x.wGroupID == "AGENT").FirstOrDefault().wCREDIT_ROLLING_RATIO_TARGET ?? 0 : 0;
            RollingMultiChart.ChartVM.ConstantLineText = Lang.txtTeamTargetType_Player_Team + Lang.txtTarget + RollingMultiChart.ChartVM.ConstantLineValue.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + "%";
            RollingMultiChart.ChartVM.ConstantLine2Text = Lang.txtTeamTargetType_Agent_Team + Lang.txtTarget + RollingMultiChart.ChartVM.ConstantLine2Value.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + "%";
            RollingMultiChart.ChartVM.BarDataList = ChartDbUtil.GetXYBarDataList(_RollingMultiLst, MDChartGroupType.TeamCompareRatio);

            BookingRatioChart.ChartVM = new UcChartXYStackedBarV2ViewModel();
            BookingRatioChart.ChartVM.AxisXTitle = "(%)";
            BookingRatioChart.ChartVM.AxisYTitle = "";
            BookingRatioChart.ChartVM.ChartTitle = Lang.txtAppointmentValidRatio;
            BookingRatioChart.ChartVM.ColorOptList = MDChartTeamCompareColorOptLst.BookingOptionsColor;
            BookingRatioChart.ChartVM.isShowConstantLine = ((pList.Where(x => x.wGroupID == "PLAYER").Select(x => x.wBOOKING_AGENT_RATIO_TARGET).FirstOrDefault() ?? 0) > 0);
            BookingRatioChart.ChartVM.isShowConstant2Line = ((pList.Where(x => x.wGroupID == "AGENT").Select(x => x.wBOOKING_AGENT_RATIO_TARGET).FirstOrDefault() ?? 0) > 0);
            BookingRatioChart.ChartVM.ConstantLineValue = BookingRatioChart.ChartVM.isShowConstantLine ? pList.Where(x => x.wGroupID == "PLAYER").FirstOrDefault().wBOOKING_AGENT_RATIO_TARGET ?? 0 : 0;
            BookingRatioChart.ChartVM.ConstantLine2Value = BookingRatioChart.ChartVM.isShowConstant2Line ? pList.Where(x => x.wGroupID == "AGENT").FirstOrDefault().wBOOKING_AGENT_RATIO_TARGET ?? 0 : 0;
            BookingRatioChart.ChartVM.ConstantLineText = Lang.txtTeamTargetType_Player_Team + Lang.txtTarget + BookingRatioChart.ChartVM.ConstantLineValue.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + "%";
            BookingRatioChart.ChartVM.ConstantLine2Text = Lang.txtTeamTargetType_Agent_Team + Lang.txtTarget + BookingRatioChart.ChartVM.ConstantLine2Value.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT) + "%";
            BookingRatioChart.ChartVM.BarDataList = ChartDbUtil.GetXYBarDataList(_BookingRatioiLst, MDChartGroupType.TeamCompareRatio);




            #endregion


            _RtnLst.Add(OperateRollingChart);
            _RtnLst.Add(CNYRollingChart);
            _RtnLst.Add(OverSeaRollingChart);
            _RtnLst.Add(ForeignRollingChart);
            _RtnLst.Add(CompRollingChart);
            _RtnLst.Add(RtnRatioChart);
            _RtnLst.Add(IOURtnRatioChart);
            _RtnLst.Add(RollingMultiChart);
            _RtnLst.Add(BookingRatioChart);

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
    public class BarChartVM {
        public UcChartXYStackedBarV2ViewModel ChartVM { get; set; }
    }
}
