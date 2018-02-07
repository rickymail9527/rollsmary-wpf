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
using SciChart.Charting.Visuals;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Media;

namespace RollsMary.Marketing.ViewModel.UserControls {
    public class UcMDChartIOURtnRatioViewModel : ViewModelBase {
        public override void Cleanup() {
            if (_UcChartXYBarIOURtnRatioVM != null) {
                _UcChartXYBarIOURtnRatioVM.Cleanup();
            }

            if (_UcChartPieIOURtnRatioVM != null) {
                _UcChartPieIOURtnRatioVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcMDChartIOURtnRatioViewModel>(TypeKey);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
        }

        private MarketingRepository __repository = new MarketingRepository();

        private GetMD_AgentDataAnalysis_V2Rt __request;

        private decimal __target = 0;


        private List<GetMD_AgentDataAnalysisV2Result> __PieChartList;
        public List<GetMD_AgentDataAnalysisV2Result> PieChartList {
            get { return __PieChartList; }
            set { Set(() => PieChartList, ref __PieChartList, value); }
        }

        private List<GetMD_AgentDataAnalysisV2Result> __BarChartList;
        public List<GetMD_AgentDataAnalysisV2Result> BarChartList {
            get { return __BarChartList; }
            set { Set(() => BarChartList, ref __BarChartList, value); }
        }

        private List<GetMD_AgentDataAnalysis_V2_Manage_IOURtnRatioResult> __IOURtnRatioDataLst;
        public List<GetMD_AgentDataAnalysis_V2_Manage_IOURtnRatioResult> IOURtnRatioDataLst {
            get { return __IOURtnRatioDataLst; }
            set { Set(() => IOURtnRatioDataLst, ref __IOURtnRatioDataLst, value); }
        }

        //LoadedLst
        //FilterLst
        private PieChartTestingViewModel _TestVM;
        public PieChartTestingViewModel TestVM {
            get {
                if (_TestVM == null) {
                    _TestVM = new PieChartTestingViewModel() {
                        ChartTitle = Lang.txtIOURtnRatio,
                        ColorOptList = MDCharIOURtnRatioColorOptLst.OptionsColor,
                        ChartWidth = 380,
                        ChartHeight = 250,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };
                }
                return _TestVM;
            }
        }




        private UCChartPieSCIViewModel _UCChartPieSCIVM;
        public UCChartPieSCIViewModel UCChartPieSCIVM {
            get {
                if (_UCChartPieSCIVM == null) {
                    _UCChartPieSCIVM = new UCChartPieSCIViewModel {
                        ChartTitle = Lang.txtIOURtnRatio,
                        ChartHeight = 300,
                        ChartWidth = 450

                    };
                }

                return _UCChartPieSCIVM;
            }
        }

        private UCChartPieSCIViewModel _UCChartPieSCIVM2;
        public UCChartPieSCIViewModel UCChartPieSCIVM2 {
            get {
                if (_UCChartPieSCIVM2 == null) {
                    _UCChartPieSCIVM2 = new UCChartPieSCIViewModel {
                        ChartTitle = Lang.txtIOURtnRatio,
                        ChartHeight = 300,
                        ChartWidth = 600

                    };
                }

                return _UCChartPieSCIVM2;
            }
        }

        private UCChartPieSCIViewModel _UCChartPieSCIVM3;
        public UCChartPieSCIViewModel UCChartPieSCIVM3 {
            get {
                if (_UCChartPieSCIVM3 == null) {
                    _UCChartPieSCIVM3 = new UCChartPieSCIViewModel {
                        ChartTitle = Lang.txtIOURtnRatio,
                        ChartHeight = 300,
                        ChartWidth = 700

                    };
                }

                return _UCChartPieSCIVM3;
            }
        }

        private UcChartXYStackedBarV2ViewModel _UcChartXYBarIOURtnRatioVM;
        public UcChartXYStackedBarV2ViewModel UcChartXYBarIOURtnRatioVM {
            get {
                if (_UcChartXYBarIOURtnRatioVM == null) {

                    List<Share.Models.Option> _color = new List<Share.Models.Option>();
                    _color.Add(new Share.Models.Option {
                        Key = "1",
                        Title = "#2ca4de",
                        Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#2ca4de"))
                    });

                    _UcChartXYBarIOURtnRatioVM = new UcChartXYStackedBarV2ViewModel() {
                        ChartTitle = Lang.txtIOURtnRatio,
                        ColorOptList = _color,
                        AxisYTitle = "(" + Lang.global_txtYearMth + ")",
                        AxisXTitle = "(" + "%" + ")",
                        TotalMargin = new System.Windows.Thickness(0, 48, 0, 0),
                        ChartHeight = 400,
                        ChartWidth = 400,
                        HorizontalBar = false,
                        IsShowLegend = false,
                        ConstantLineValue = 98,
                        ConstantLineText = string.Format("{0}%", 98)


                    };
                }
                return _UcChartXYBarIOURtnRatioVM;
            }
        }


        private UcChartPieViewModel _UcChartPieIOURtnRatioVM;
        public UcChartPieViewModel UcChartPieIOURtnRatioVM {
            get {
                if (_UcChartPieIOURtnRatioVM == null) {
                    _UcChartPieIOURtnRatioVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtIOURtnRatio,
                        ColorOptList = MDCharIOURtnRatioColorOptLst.OptionsColor,
                        ChartWidth = 470,
                        ChartHeight = 470,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };
                }
                return _UcChartPieIOURtnRatioVM;
            }
        }



        public override void Set_ViewModel() {
            //FunctionCd = ViewModelCode.;
            LoadRegisterData();
            base.Set_ViewModel();
        }

        public void LoadData() {
            List<IPieSegmentViewModel> SCIPieLst = new List<IPieSegmentViewModel>();
            SCIPieLst.Add(new SCIPieModel {
                Value = 75,
                Fill = MDCharIOURtnRatioColorOptLst.OptionsColor.Where(x => x.Key == "1").FirstOrDefault().Color,
                Percentage = 75,
                Name = "過期M",
                SubDesc = string.Format("{0}, {1:P0}" + Environment.NewLine + "{2}{3}", "55,000" + Lang.txt10K, 75, 560, Lang.wGroupAgentCnt),
            });

            SCIPieLst.Add(new SCIPieModel {
                Value = 11,
                Fill = MDCharIOURtnRatioColorOptLst.OptionsColor.Where(x => x.Key == "2").FirstOrDefault().Color,
                Percentage = 11,
                Name = "本月回M",
                SubDesc = string.Format("{0}, {1:P0}" + Environment.NewLine + "{2}{3}", "6,000" + Lang.txt10K, 11, 60, Lang.wGroupAgentCnt),
            });

            SCIPieLst.Add(new SCIPieModel {
                Value = 7,
                Fill = MDCharIOURtnRatioColorOptLst.OptionsColor.Where(x => x.Key == "3").FirstOrDefault().Color,
                Percentage = 7,
                Name = "未過期M",
                SubDesc = string.Format("{0}, {1:P0}" + Environment.NewLine + "{2}{3}", "6,000" + Lang.txt10K, 11, 60, Lang.wGroupAgentCnt),
            });

            SCIPieLst.Add(new SCIPieModel {
                Value = 7,
                Fill = MDCharIOURtnRatioColorOptLst.OptionsColor.Where(x => x.Key == "4").FirstOrDefault().Color,
                Percentage = 7,
                Name = "新批M",
                SubDesc = string.Format("{0}, {1:P0}" + Environment.NewLine + "{2}{3}", "3,800" + Lang.txt10K, 7, 2, Lang.wGroupAgentCnt),
            });

            UCChartPieSCIVM.SegmentsDataCollection = new System.Collections.ObjectModel.ObservableCollection<IPieSegmentViewModel>(SCIPieLst.OrderBy(x => x.Percentage));

            UCChartPieSCIVM2.SegmentsDataCollection = new System.Collections.ObjectModel.ObservableCollection<IPieSegmentViewModel>(SCIPieLst.OrderBy(x => x.Percentage));



            List<IPieSegmentViewModel> SCIPieLst2 = new List<IPieSegmentViewModel>();
            SCIPieLst2.Add(new SCIPieModel {
                Value = 1,
                Fill = MDCharIOURtnRatioColorOptLst.OptionsColor.Where(x => x.Key == "1").FirstOrDefault().Color,
                Percentage = 1,
                Name = "當月殺數及轉碼排名股東/代理/玩家飯局",
                SubDesc = string.Format("{0}, {1:P0}" + Environment.NewLine + "{2}{3}", "55,000" + Lang.txt10K, 75, 560, Lang.wGroupAgentCnt),
            });

            SCIPieLst2.Add(new SCIPieModel {
                Value = 5,
                Fill = MDCharIOURtnRatioColorOptLst.OptionsColor.Where(x => x.Key == "2").FirstOrDefault().Color,
                Percentage = 5,
                Name = "有轉碼超過12個月從沒約見",
                SubDesc = string.Format("{0}, {1:P0}" + Environment.NewLine + "{2}{3}", "6,000" + Lang.txt10K, 11, 60, Lang.wGroupAgentCnt),
            });

            SCIPieLst2.Add(new SCIPieModel {
                Value = 5,
                Fill = MDCharIOURtnRatioColorOptLst.OptionsColor.Where(x => x.Key == "3").FirstOrDefault().Color,
                Percentage = 5,
                Name = "批額500以上12個月內或從沒約見",
                SubDesc = string.Format("{0}, {1:P0}" + Environment.NewLine + "{2}{3}", "6,000" + Lang.txt10K, 11, 60, Lang.wGroupAgentCnt),
            });

            SCIPieLst2.Add(new SCIPieModel {
                Value = 20,
                Fill = MDCharIOURtnRatioColorOptLst.OptionsColor.Where(x => x.Key == "4").FirstOrDefault().Color,
                Percentage = 20,
                Name = "連續三個月轉碼下跌約見",
                SubDesc = string.Format("{0}, {1:P0}" + Environment.NewLine + "{2}{3}", "3,800" + Lang.txt10K, 7, 2, Lang.wGroupAgentCnt),
            });
            SCIPieLst2.Add(new SCIPieModel {
                Value = 20,
                Fill = MDCharIOURtnRatioColorOptLst.OptionsColor.Where(x => x.Key == "4").FirstOrDefault().Color,
                Percentage = 20,
                Name = "批額戶口60天無轉碼約見",
                SubDesc = string.Format("{0}, {1:P0}" + Environment.NewLine + "{2}{3}", "3,800" + Lang.txt10K, 7, 2, Lang.wGroupAgentCnt),
            });

            SCIPieLst2.Add(new SCIPieModel {
                Value = 45,
                Fill = MDCharIOURtnRatioColorOptLst.OptionsColor.Where(x => x.Key == "4").FirstOrDefault().Color,
                Percentage = 45,
                Name = "當月新增批額及佣金條件反映業績下跌或不轉碼約見",
                SubDesc = string.Format("{0}, {1:P0}" + Environment.NewLine + "{2}{3}", "3,800" + Lang.txt10K, 7, 2, Lang.wGroupAgentCnt),
            });

            UCChartPieSCIVM3.SegmentsDataCollection = new System.Collections.ObjectModel.ObservableCollection<IPieSegmentViewModel>(SCIPieLst2.OrderBy(x => x.Percentage));

            //List<PieData> PieLst = new List<PieData>();
            //PieLst.Add(new PieData {
            //    wValue = 75,
            //    wColor = "#2ca4de",
            //    wDesc = string.Format("{0}, {1:P0}" + Environment.NewLine + "{2}{3}", "55,000" + Lang.txt10K, 75, 560, Lang.wGroupAgentCnt),
            //    wPointTitle = "過期M"

            //});

            //PieLst.Add(new PieData {
            //    wValue = 11,
            //    wColor = "#601986",
            //    wDesc = string.Format("{0}, {1:P0}" + Environment.NewLine + "{2}{3}", "6,000" + Lang.txt10K, 11, 60, Lang.wGroupAgentCnt),
            //    wPointTitle = "本月回M"

            //});

            //PieLst.Add(new PieData {
            //    wValue = 7,
            //    wColor = "#7266ba",
            //    wDesc = string.Format("{0}, {1:P0}" + Environment.NewLine + "{2}{3}", "3,800" + Lang.txt10K, 7, 10, Lang.wGroupAgentCnt),
            //    wPointTitle = "未過期M"

            //});

            //PieLst.Add(new PieData {
            //    wValue = 7,
            //    wColor = "#1264c1",
            //    wDesc = string.Format("{0}, {1:P0}" + Environment.NewLine + "{2}{3}", "3,800" + Lang.txt10K, 7, 2, Lang.wGroupAgentCnt),
            //    wPointTitle = "新批M"

            //});
            //TestVM.PieDataList = PieLst;
            //TestVM.wTitle = "收帳率週期";

            LoadIOURatio();
        }

        public void SetRequest(long pUsrRid, string pYearMth, string pLineGrp, string pRole, long pTeamRID) {
            __request = new GetMD_AgentDataAnalysis_V2Rt() {
                pUsrRid = pUsrRid,
                pYearMonth = pYearMth,
                pLineGrp = pLineGrp,
                pRole = pRole,
                pTeamRID = pTeamRID

            };
        }

        private async void LoadIOURatio() {
            if (__request == null)
                return;

            try {
                IsBusy = true;
                GetMD_AgentDataAnalysis_V2_Manage_IOURtnRatioRp _u = await __repository.GetMD_AgentDataAnalysis_V2_Manage_IOURtnRatioAsync(__request);
                PieChartList = new List<GetMD_AgentDataAnalysisV2Result>();
                BarChartList = new List<GetMD_AgentDataAnalysisV2Result>();
                if (_u.msg == "OK" && _u.wLst != null && _u.wLst.Count() > 0) {
                    IOURtnRatioDataLst = _u.wLst.ToList();

                    __target = IOURtnRatioDataLst.Select(s => s.wTarget).FirstOrDefault() ?? 0;

                    LoadBarCharList(IOURtnRatioDataLst);

                } else {
                    ShowMessage(DialogType.Caution, Lang.txtNoData);

                    LoadPieCharList(null);
                }
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadBarCharList(List<GetMD_AgentDataAnalysis_V2_Manage_IOURtnRatioResult> pList) {
            List<GetMD_AgentDataAnalysisV2Result> _rtn = new List<GetMD_AgentDataAnalysisV2Result>();

            foreach (var item in pList) {
                decimal _percent = 0;
                if (item.wTtlIOU >= 0 && item.wTtlRTN.Value > 0) _percent = (item.wTtlRTN.Value / item.wTtlIOU.Value) * 100;
                _rtn.Add(new GetMD_AgentDataAnalysisV2Result() {
                    wGroupCode = item.wYearMth,
                    wGroupName = item.wYearMth.Substring(0, 4) + "-" + item.wYearMth.Substring(4, 2),
                    wGroupAmtHKD = _percent,
                    wGroupType = "IOURtnRatio"
                });
            }

            UcChartXYBarIOURtnRatioVM.ConstantLineValue = __target;
            UcChartXYBarIOURtnRatioVM.ConstantLineText = string.Format("{0:0}%", __target);
            UcChartXYBarIOURtnRatioVM.BarDataList = ChartDbUtil.GetXYBarDataList(_rtn, MDChartGroupType.IOURtnRatio);
            UcChartXYBarIOURtnRatioVM.HorizontalBar = false;


            LoadPieCharList(pList.OrderByDescending(x => x.wYearMth).FirstOrDefault());

        }

        private void LoadPieCharList(GetMD_AgentDataAnalysis_V2_Manage_IOURtnRatioResult pList) {
            List<GetMD_AgentDataAnalysisV2Result> _rtn = new List<GetMD_AgentDataAnalysisV2Result>();

            if (pList == null) {



                _rtn.Add(new GetMD_AgentDataAnalysisV2Result() {
                    wGroupType = "IOURtnRatio",
                    wGroupCode = "TtlIOU",
                    wGroupName = Lang.txtNewCreditM,
                    wGroupAmtHKD = 0,
                    wGroupAgentCnt = 0,
                    wGroupPercent = 0

                });

                _rtn.Add(new GetMD_AgentDataAnalysisV2Result() {
                    wGroupType = "IOURtnRatio",
                    wGroupCode = "TtlRTN",
                    wGroupName = Lang.txtcurMthRtnM,
                    wGroupAmtHKD = 0,
                    wGroupAgentCnt = 0,
                    wGroupPercent = 0

                });

                _rtn.Add(new GetMD_AgentDataAnalysisV2Result() {
                    wGroupType = "IOURtnRatio",
                    wGroupCode = "wTtlRealOutStanding_OD",
                    wGroupName = Lang.global_optMarker_M,
                    wGroupAmtHKD = 0,
                    wGroupAgentCnt = 0,
                    wGroupPercent = 0

                });

                _rtn.Add(new GetMD_AgentDataAnalysisV2Result() {
                    wGroupType = "IOURtnRatio",
                    wGroupCode = "wTtlRealOutStanding_NOOD",
                    wGroupName = Lang.txtNonExpiredMarker,
                    wGroupAmtHKD = 0,
                    wGroupAgentCnt = 0,
                    wGroupPercent = 0,

                });
            } else {
                decimal _TotalCnt = (pList.wIOUAgentCnt ?? 0) + (pList.wNOODAgentCnt ?? 0) + (pList.wODAgentCnt ?? 0) + (pList.wRtnAgentCnt ?? 0);
                _rtn.Add(new GetMD_AgentDataAnalysisV2Result() {
                    wGroupType = "IOURtnRatio",
                    wGroupCode = "TtlIOU",
                    wGroupName = Lang.txtNewCreditM,
                    wGroupAmtHKD = pList.wTtlIOU,
                    wGroupAgentCnt = pList.wIOUAgentCnt,
                    wGroupPercent = (_TotalCnt > 0 ? (pList.wIOUAgentCnt ?? 0) / _TotalCnt : 0) * 100

                });

                _rtn.Add(new GetMD_AgentDataAnalysisV2Result() {
                    wGroupType = "IOURtnRatio",
                    wGroupCode = "TtlRTN",
                    wGroupName = Lang.txtcurMthRtnM,
                    wGroupAmtHKD = pList.wTtlRTN,
                    wGroupAgentCnt = pList.wRtnAgentCnt,
                    wGroupPercent = (_TotalCnt > 0 ? (pList.wRtnAgentCnt ?? 0) / _TotalCnt : 0) * 100

                });

                _rtn.Add(new GetMD_AgentDataAnalysisV2Result() {
                    wGroupType = "IOURtnRatio",
                    wGroupCode = "wTtlRealOutStanding_OD",
                    wGroupName = Lang.global_optMarker_M,
                    wGroupAmtHKD = pList.wTtlRealOutStanding_OD,
                    wGroupAgentCnt = pList.wODAgentCnt,
                    wGroupPercent = (_TotalCnt > 0 ? (pList.wODAgentCnt ?? 0) / _TotalCnt : 0) * 100

                });

                _rtn.Add(new GetMD_AgentDataAnalysisV2Result() {
                    wGroupType = "IOURtnRatio",
                    wGroupCode = "wTtlRealOutStanding_NOOD",
                    wGroupName = Lang.txtNonExpiredMarker,
                    wGroupAmtHKD = pList.wTtlRealOutStanding_NOOD,
                    wGroupAgentCnt = pList.wNOODAgentCnt,
                    wGroupPercent = (_TotalCnt > 0 ? (pList.wNOODAgentCnt ?? 0) / _TotalCnt : 0) * 100

                });
            }

            //List<ChartPieModel> _DataList = 
            if (pList != null) UcChartPieIOURtnRatioVM.ChartTitle = string.Format("{0} ({1})", Lang.txtIOURtnRatio, pList.wYearMth.Substring(0, 4) + "-" + pList.wYearMth.Substring(4, 2));
            UcChartPieIOURtnRatioVM.PieDataList = ChartDbUtil.GetChartPieDataList(_rtn, MDChartGroupType.IOURtnRatio, MDChartGroupPercentBy.GroupAgentCnt, true); ;


        }

        private void LoadRegisterData() {
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
        }

        private void OnCreatePageFromChart(ChartDisplayModelMessage _message) {
            int a = 0;
            if (this.IOURtnRatioDataLst != null && IOURtnRatioDataLst.Count > 0 && int.TryParse(_message.wGroupTypeCode, out a))
                LoadPieCharList(IOURtnRatioDataLst.Where(x => x.wYearMth == _message.wGroupTypeCode).FirstOrDefault());
        }



    }
}
