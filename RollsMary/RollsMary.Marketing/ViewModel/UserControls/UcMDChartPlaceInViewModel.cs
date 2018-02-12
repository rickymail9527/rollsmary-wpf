using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls.Chart;
using RollsMary.Marketing.Helpers;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Model;
using RollsMary.Marketing.Service;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst.Marketing;
using RollsMary.Share.Models;
using RollsMary.Share.Models.Chart;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Marketing.ViewModel.UserControls {
    public class UcMDChartPlaceInViewModel : ViewModelBase {
        public override void Cleanup() {

            if (_UcChartPieAreaCurYearMthPlaceInVM != null) {
                _UcChartPieAreaCurYearMthPlaceInVM.Cleanup();
            }

            if (_UcChartPieAreaCreditPlaceInVM != null) {
                _UcChartPieAreaCreditPlaceInVM.Cleanup();
            }

            if (_UcChartPieAreaCashAndMarkerPlaceInVM != null) {
                _UcChartPieAreaCashAndMarkerPlaceInVM.Cleanup();
            }

            if (_UcChartPieAreaTripTypePlaceInVM != null) {
                _UcChartPieAreaTripTypePlaceInVM.Cleanup();
            }

            if (_UcChartPieAreaPlaceInGiftVM != null) {
                _UcChartPieAreaPlaceInGiftVM.Cleanup();
            }

            if (_UcChartPieAreaPlaceInRecordVM != null) {
                _UcChartPieAreaPlaceInRecordVM.Cleanup();
            }


            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcMDChartAgentChangeViewModel>(TypeKey);
            base.Cleanup();
        }

        private MarketingRepository __repository = new MarketingRepository();

        private GetMD_AgentDataAnalysis_V2Rt __request;

        private List<GetMD_AgentDataAnalysisV2Result> __resultList;
        public List<GetMD_AgentDataAnalysisV2Result> ResultList {
            get { return __resultList; }
            set { Set(() => ResultList, ref __resultList, value); }
        }

        #region 入場

        /// <summary>
        /// 本月入場
        /// </summary>
        private UcChartPieViewModel _UcChartPieAreaCurYearMthPlaceInVM;
        public UcChartPieViewModel UcChartPieAreaCurYearMthPlaceInVM {
            get {
                if (_UcChartPieAreaCurYearMthPlaceInVM == null) {
                    _UcChartPieAreaCurYearMthPlaceInVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtMthCheckIn,
                        // ChartWidth = 470,
                        //ChartHeight = 470,
                        ChartRotation = 45,
                        ColorOptList = MDChartPlaceInColorOptLst.OptionsColor2,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };

                }
                return _UcChartPieAreaCurYearMthPlaceInVM;

            }
            set { Set(() => UcChartPieAreaCurYearMthPlaceInVM, ref _UcChartPieAreaCurYearMthPlaceInVM, value); }
        }

        /// <summary>
        /// 批額入場
        /// </summary>
        private UcChartPieViewModel _UcChartPieAreaCreditPlaceInVM;
        public UcChartPieViewModel UcChartPieAreaCreditPlaceInVM {
            get {
                if (_UcChartPieAreaCreditPlaceInVM == null) {
                    _UcChartPieAreaCreditPlaceInVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.RollSourceType_CREDIT + Lang.txtCheckIn,
                        //  ChartWidth = 470,
                        //   ChartHeight = 470,
                        ChartRotation = 45,
                        ColorOptList = MDChartPlaceInColorOptLst.OptionsColor3,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };

                }
                return _UcChartPieAreaCreditPlaceInVM;

            }
            set { Set(() => UcChartPieAreaCreditPlaceInVM, ref _UcChartPieAreaCreditPlaceInVM, value); }
        }
        /// <summary>
        /// 現金及借貸入場
        /// </summary>
        private UcChartPieViewModel _UcChartPieAreaCashAndMarkerPlaceInVM;
        public UcChartPieViewModel UcChartPieAreaCashAndMarkerPlaceInVM {
            get {
                if (_UcChartPieAreaCashAndMarkerPlaceInVM == null) {
                    _UcChartPieAreaCashAndMarkerPlaceInVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtMDChartGroupType_CashAndMarkerPlaceIn,
                        //ChartWidth = 470,
                        //  ChartHeight = 470,
                        ChartRotation = 45,
                        ColorOptList = MDChartPlaceInColorOptLst.OptionsColor4,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };

                }
                return _UcChartPieAreaCashAndMarkerPlaceInVM;

            }
            set { Set(() => UcChartPieAreaCashAndMarkerPlaceInVM, ref _UcChartPieAreaCashAndMarkerPlaceInVM, value); }
        }

        /// <summary>
        /// 類別
        /// </summary>
        private UcChartPieViewModel _UcChartPieAreaTripTypePlaceInVM;
        public UcChartPieViewModel UcChartPieAreaTripTypePlaceInVM {
            get {
                if (_UcChartPieAreaTripTypePlaceInVM == null) {
                    _UcChartPieAreaTripTypePlaceInVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.global_txtType,
                        // ChartWidth = 470,
                        //  ChartHeight = 470,
                        ChartRotation = 45,
                        ColorOptList = MDChartPlaceInColorOptLst.OptionsColor3,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };

                }
                return _UcChartPieAreaTripTypePlaceInVM;

            }
            set { Set(() => UcChartPieAreaTripTypePlaceInVM, ref _UcChartPieAreaTripTypePlaceInVM, value); }
        }

        /// <summary>
        /// 入場禮遇
        /// </summary>
        private UcChartPieViewModel _UcChartPieAreaPlaceInGiftVM;
        public UcChartPieViewModel UcChartPieAreaPlaceInGiftVM {
            get {
                if (_UcChartPieAreaPlaceInGiftVM == null) {
                    _UcChartPieAreaPlaceInGiftVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtCheckIn + Lang.txtCOMP,
                        // ChartWidth = 470,
                        // ChartHeight = 470,
                        ColorOptList = MDChartPlaceInColorOptLst.OptionsColor2,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };

                }
                return _UcChartPieAreaPlaceInGiftVM;

            }
            set { Set(() => UcChartPieAreaPlaceInGiftVM, ref _UcChartPieAreaPlaceInGiftVM, value); }
        }
        /// <summary>
        /// 入場記錄
        /// </summary>
        private UcChartPieViewModel _UcChartPieAreaPlaceInRecordVM;
        public UcChartPieViewModel UcChartPieAreaPlaceInRecordVM {
            get {
                if (_UcChartPieAreaPlaceInRecordVM == null) {
                    _UcChartPieAreaPlaceInRecordVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.typeENTER_LEAVE_GAME_RECORD_Core,
                        // ChartWidth = 470,
                        //  ChartHeight = 470,
                        ColorOptList = MDChartPlaceInColorOptLst.OptionsColor,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };

                }
                return _UcChartPieAreaPlaceInRecordVM;

            }
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.UCMDCHARTPLACEIN;
            base.Set_ViewModel();
        }

        public void LoadData() {
            LoadPlaceIn();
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

        private async void LoadPlaceIn() {
            if (__request == null)
                return;

            try {
                IsBusy = true;
                GetMD_AgentDataAnalysis_V2_PlaceInRp _u = await __repository.GetMD_AgentDataAnalysis_V2_PlaceInAsync(__request);
                ResultList = new List<GetMD_AgentDataAnalysisV2Result>();
                if (_u.msg == "OK" && _u.wLst != null) {
                    _u.wLst.ToList().ForEach(q => ResultList.Add(q.CastWithPropertyNames<GetMD_AgentDataAnalysisV2Result>()));
                    LoadChartPieData();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + _u.msg);
                }
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadChartPieData() {
            int _ChartRotation = 0;
            if (ResultList != null && ResultList.Count() > 0) {
                //3.1 入場-> 本月入場
                List<ChartPieModel> _CurYearMthPlaceInDataList = ChartDbUtil.GetChartPieDataList(ResultList, MDChartGroupType.CurYearMthPlaceIn, MDChartGroupPercentBy.GroupAgentCnt, true);
                _ChartRotation = ChartDbUtil.GetChartRotation(_CurYearMthPlaceInDataList, MDChartGroupType.CurYearMthPlaceIn);
                UcChartPieAreaCurYearMthPlaceInVM = UpdateUcChartPieRation(UcChartPieAreaCurYearMthPlaceInVM, _ChartRotation);
                UcChartPieAreaCurYearMthPlaceInVM.PieDataList = _CurYearMthPlaceInDataList;

                //3.2 入場-> 批額入場
                List<ChartPieModel> _CreditPlaceInDataList = ChartDbUtil.GetChartPieDataList(ResultList, MDChartGroupType.CreditPlaceIn, MDChartGroupPercentBy.GroupAgentCnt, true);
                _ChartRotation = ChartDbUtil.GetChartRotation(_CreditPlaceInDataList, MDChartGroupType.CreditPlaceIn);
                UcChartPieAreaCreditPlaceInVM = UpdateUcChartPieRation(UcChartPieAreaCreditPlaceInVM, _ChartRotation);
                UcChartPieAreaCreditPlaceInVM.PieDataList = _CreditPlaceInDataList;


                //3.3入場-> 現金及借貸入場
                List<ChartPieModel> _CashAndMarkerPlaceInDataList = ChartDbUtil.GetChartPieDataList(ResultList, MDChartGroupType.CashAndMarkerPlaceIn, MDChartGroupPercentBy.GroupAgentCnt, true);
                _ChartRotation = ChartDbUtil.GetChartRotation(_CashAndMarkerPlaceInDataList, MDChartGroupType.CashAndMarkerPlaceIn);
                UcChartPieAreaCashAndMarkerPlaceInVM = UpdateUcChartPieRation(UcChartPieAreaCashAndMarkerPlaceInVM, _ChartRotation);
                UcChartPieAreaCashAndMarkerPlaceInVM.PieDataList = _CashAndMarkerPlaceInDataList;


                //3.4 入場-> 類別
                List<ChartPieModel> _TripTypePlaceInDataList = ChartDbUtil.GetChartPieDataList(ResultList, MDChartGroupType.TripType, MDChartGroupPercentBy.GroupAgentCnt, true);
                _ChartRotation = ChartDbUtil.GetChartRotation(_TripTypePlaceInDataList, MDChartGroupType.TripType);
                UcChartPieAreaTripTypePlaceInVM = UpdateUcChartPieRation(UcChartPieAreaTripTypePlaceInVM, _ChartRotation);
                UcChartPieAreaTripTypePlaceInVM.PieDataList = _TripTypePlaceInDataList;


                //3.5 入場-> 入場禮遇
                List<ChartPieModel> _PlaceInGiftDataList = ChartDbUtil.GetChartPieDataList(ResultList, MDChartGroupType.PlaceInGift, MDChartGroupPercentBy.GroupAgentCnt, true);
                _ChartRotation = ChartDbUtil.GetChartRotation(_PlaceInGiftDataList, MDChartGroupType.PlaceInGift);
                UcChartPieAreaPlaceInGiftVM = UpdateUcChartPieRation(UcChartPieAreaPlaceInGiftVM, _ChartRotation);
                UcChartPieAreaPlaceInGiftVM.PieDataList = _PlaceInGiftDataList;

                //3.6 入場-> 入場記錄
                List<ChartPieModel> _AreaPlaceInRecordDataList = ChartDbUtil.GetChartPieDataList(ResultList, MDChartGroupType.PlaceInRecord, MDChartGroupPercentBy.GroupAgentCnt, true);
                UcChartPieAreaPlaceInRecordVM.PieDataList = _AreaPlaceInRecordDataList;

            }
        }

        private UcChartPieViewModel UpdateUcChartPieRation(UcChartPieViewModel pVm, int pChartRation) {
            string _ChartTitle = pVm.ChartTitle;
            List<Option> _colorOptList = pVm.ColorOptList;
            bool _IsVisChartTitle = pVm.IsVisChartTitle;
            int _ChartWidth = pVm.ChartWidth;
            int _ChartHeight = pVm.ChartHeight;
            System.Windows.Visibility _IsVisChartLastDesc = pVm.IsVisChartLastDesc;
            System.Windows.Media.SweepDirection _ChartSweepDirection = pVm.ChartSweepDirection;
            DevExpress.Xpf.Charts.ResolveOverlappingMode _ChartResolveOverlappingMode = pVm.ChartResolveOverlappingMode;

            pVm.Cleanup();
            pVm = new UcChartPieViewModel() {
                ChartTitle = _ChartTitle,
                ColorOptList = _colorOptList,
                IsVisChartTitle = _IsVisChartTitle,
                ChartRotation = pChartRation,
                ChartWidth = _ChartWidth,
                ChartHeight = _ChartHeight,
                IsVisChartLastDesc = _IsVisChartLastDesc,
                ChartSweepDirection = _ChartSweepDirection,
                ChartResolveOverlappingMode = _ChartResolveOverlappingMode
            };
            return pVm;
        }

        #endregion

    }
}
