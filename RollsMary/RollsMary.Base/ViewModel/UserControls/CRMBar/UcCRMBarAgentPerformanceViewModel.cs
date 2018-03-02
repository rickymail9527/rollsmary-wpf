using System.Collections.Generic;
using System.Windows;

namespace RollsMary.Base.ViewModel.UserControls.CRMBar {
    public class UcCRMBarAgentPerformanceViewModel : ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMBarAgentPerformanceViewModel>(TypeKey);
        }

        #region private properties
        //private string __wAuthCName = "";
        //private string __wAgentCodeIn = "";
        //private string __wAuthAgentCodeIn = null;

        private Service.BaseRepository __repository = new Service.BaseRepository();
        #endregion private properties

        #region commands


        #endregion commands

        #region getters and setters

        private string __NearRollingtxt;
        public string NearRollingtxt {
            get { return __NearRollingtxt; }
            set {
                Set(() => NearRollingtxt, ref __NearRollingtxt, value);
            }
        }

        private string __HighestRollgHKD;
        public string HighestRollgHKD {
            get { return __HighestRollgHKD; }
            set {
                Set(() => HighestRollgHKD, ref __HighestRollgHKD, value);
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

        private List<BarCharItem> __BarCharItemList;

        public List<BarCharItem> BarCharItemList {
            get { return __BarCharItemList; }
            set {
                Set(() => BarCharItemList, ref __BarCharItemList, value);
            }
        }

        private List<CircleItem> __CircleItemList;

        public List<CircleItem> CircleItemList {
            get { return __CircleItemList; }
            set {
                Set(() => CircleItemList, ref __CircleItemList, value);
            }
        }







        #endregion

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "UCAGENTAUTH";
        }



        #endregion public functions

        #region private functions


        #endregion private functions
    }
    public class BarCharItem {
        public decimal BarHeight { get; set; }
        public string BarColor { get; set; }

    }
    public class CircleItem {

        public decimal CircleHeight { get; set; }
        public decimal CircleWidth { get; set; }
        public decimal CircleFontSize { get; set; }
        public string CircleBackGroundColor { get; set; }
        public string CircleText { get; set; }
        public string CircleTextColor { get; set; }
        public string CircleColor { get; set; }
        public string CircleCode { get; set; }


    }
}
