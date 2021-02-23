using RollsMary.Base.Service;
using RollsMary.Share.Models.Chart;
using RollsMary.Share.Resources;

namespace RollsMary.Base.ViewModel.Popup {
    public class PopUpMDCustomerTargetViewModel : ViewModelBase {
        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopUpMDCustomerTargetViewModel>(TypeKey);
        }

        private BaseRepository __repository;

        public PopUpMDCustomerTargetViewModel() {
            __repository = new BaseRepository();

        }

        #region getter and setter
        private MDTopAccountModel _topAccountData;
        public MDTopAccountModel TopAccountData {
            get { return _topAccountData; }
            set { Set(() => TopAccountData, ref _topAccountData, value); SetToolTips(); }
        }

        private string __teamGroupID;

        public string TeamGroupID {
            get { return __teamGroupID; }
            set { Set(() => TeamGroupID, ref __teamGroupID, value); RaisePropertyChanged("IsAgentTeam"); }
        }

        public bool IsAgentTeam {
            get { return TeamGroupID == "AGENT"; }
        }

        private string _TargetRollingMarkerTips;
        public string TargetRollingMarkerTips {
            get { return _TargetRollingMarkerTips; }
            set { Set(() => TargetRollingMarkerTips, ref _TargetRollingMarkerTips, value); }
        }

        private string _TargetRollingCashTips;
        public string TargetRollingCashTips {
            get { return _TargetRollingCashTips; }
            set { Set(() => TargetRollingCashTips, ref _TargetRollingCashTips, value); }
        }

        private string _TargetRollingOperateTips;
        public string TargetRollingOperateTips {
            get { return _TargetRollingOperateTips; }
            set { Set(() => TargetRollingOperateTips, ref _TargetRollingOperateTips, value); }
        }

        private string _TargetRollingCNYTips;
        public string TargetRollingCNYTips {
            get { return _TargetRollingCNYTips; }
            set { Set(() => TargetRollingCNYTips, ref _TargetRollingCNYTips, value); }
        }

        private string _TargetRetentionRatioTips;
        public string TargetRetentionRatioTips {
            get { return _TargetRetentionRatioTips; }
            set { Set(() => TargetRetentionRatioTips, ref _TargetRetentionRatioTips, value); }
        }

        private string _TargetRollingMultipleTips;
        public string TargetRollingMultipleTips {
            get { return _TargetRollingMultipleTips; }
            set { Set(() => TargetRollingMultipleTips, ref _TargetRollingMultipleTips, value); }
        }

        private string _TargetBookingAgentRatioTips;
        public string TargetBookingAgentRatioTips {
            get { return _TargetBookingAgentRatioTips; }
            set { Set(() => TargetBookingAgentRatioTips, ref _TargetBookingAgentRatioTips, value); }
        }

        private string _TargetTotalOverSeaRollingTips;
        public string TargetTotalOverSeaRollingTips {
            get { return _TargetTotalOverSeaRollingTips; }
            set { Set(() => TargetTotalOverSeaRollingTips, ref _TargetTotalOverSeaRollingTips, value); }
        }

        private string _TargetTotalForeignTourCntTips;
        public string TargetTotalForeignTourCntTips {
            get { return _TargetTotalForeignTourCntTips; }
            set { Set(() => TargetTotalForeignTourCntTips, ref _TargetTotalForeignTourCntTips, value); }
        }

        private string _TargetCurrentMonthNewAgentCntTips;
        public string TargetCurrentMonthNewAgentCntTips {
            get { return _TargetCurrentMonthNewAgentCntTips; }
            set { Set(() => TargetCurrentMonthNewAgentCntTips, ref _TargetCurrentMonthNewAgentCntTips, value); }
        }

        private string _TargetCurrentMonthNewAgentRollingTips;
        public string TargetCurrentMonthNewAgentRollingTips {
            get { return _TargetCurrentMonthNewAgentRollingTips; }
            set { Set(() => TargetCurrentMonthNewAgentRollingTips, ref _TargetCurrentMonthNewAgentRollingTips, value); }
        }

        private string _TargetCurrentMonthNewMarkerAgentCntTips;
        public string TargetCurrentMonthNewMarkerAgentCntTips {
            get { return _TargetCurrentMonthNewMarkerAgentCntTips; }
            set { Set(() => TargetCurrentMonthNewMarkerAgentCntTips, ref _TargetCurrentMonthNewMarkerAgentCntTips, value); }
        }

        private string _TargetRollingAgentCntTips;
        public string TargetRollingAgentCntTips {
            get { return _TargetRollingAgentCntTips; }
            set { Set(() => TargetRollingAgentCntTips, ref _TargetRollingAgentCntTips, value); }
        }

        private string _TargetMarkerAgentCntTips;
        public string TargetMarkerAgentCntTips {
            get { return _TargetMarkerAgentCntTips; }
            set { Set(() => TargetMarkerAgentCntTips, ref _TargetMarkerAgentCntTips, value); }
        }

        private string _TargetOperateAgentCntTips;
        public string TargetOperateAgentCntTips {
            get { return _TargetOperateAgentCntTips; }
            set { Set(() => TargetOperateAgentCntTips, ref _TargetOperateAgentCntTips, value); }
        }

        private string _TargetCNYAgentCntTips;
        public string TargetCNYAgentCntTips {
            get { return _TargetCNYAgentCntTips; }
            set { Set(() => TargetCNYAgentCntTips, ref _TargetCNYAgentCntTips, value); }
        }

        private string _TargetAandBAgentCntTips;
        public string TargetAandBAgentCntTips {
            get { return _TargetAandBAgentCntTips; }
            set { Set(() => TargetAandBAgentCntTips, ref _TargetAandBAgentCntTips, value); }
        }

        private string _TargetTotalRollingTelAgentCntTips;
        public string TargetTotalRollingTelAgentCntTips {
            get { return _TargetTotalRollingTelAgentCntTips; }
            set { Set(() => TargetTotalRollingTelAgentCntTips, ref _TargetTotalRollingTelAgentCntTips, value); }
        }

        private string _TargetTotalTelebetAgentCntTips;
        public string TargetTotalTelebetAgentCntTips {
            get { return _TargetTotalTelebetAgentCntTips; }
            set { Set(() => TargetTotalTelebetAgentCntTips, ref _TargetTotalTelebetAgentCntTips, value); }
        }

        private string _TargetTotalRollingTips;
        public string TargetTotalRollingTips {
            get { return _TargetTotalRollingTips; }
            set { Set(() => TargetTotalRollingTips, ref _TargetTotalRollingTips, value); }
        }

        private string _TargetTotalRollingTelTips;
        public string TargetTotalRollingTelTips {
            get { return _TargetTotalRollingTelTips; }
            set { Set(() => TargetTotalRollingTelTips, ref _TargetTotalRollingTelTips, value); }
        }

        private string _TargetTotalRollingTelebetTips;
        public string TargetTotalRollingTelebetTips {
            get { return _TargetTotalRollingTelebetTips; }
            set { Set(() => TargetTotalRollingTelebetTips, ref _TargetTotalRollingTelebetTips, value); }
        }

        private string _TargetAreaMacauTips;
        public string TargetAreaMacauTips {
            get { return _TargetAreaMacauTips; }
            set { Set(() => TargetAreaMacauTips, ref _TargetAreaMacauTips, value); }
        }

        private string _TargetAreaPhilippinesTips;
        public string TargetAreaPhilippinesTips {
            get { return _TargetAreaPhilippinesTips; }
            set { Set(() => TargetAreaPhilippinesTips, ref _TargetAreaPhilippinesTips, value); }
        }

        private string _TargetAreaKoreaTips;
        public string TargetAreaKoreaTips {
            get { return _TargetAreaKoreaTips; }
            set { Set(() => TargetAreaKoreaTips, ref _TargetAreaKoreaTips, value); }
        }

        private string _TargetAreaVietnamTips;
        public string TargetAreaVietnamTips {
            get { return _TargetAreaVietnamTips; }
            set { Set(() => TargetAreaVietnamTips, ref _TargetAreaVietnamTips, value); }
        }

        private string _TargetAreaAustraliaTips;
        public string TargetAreaAustraliaTips {
            get { return _TargetAreaAustraliaTips; }
            set { Set(() => TargetAreaAustraliaTips, ref _TargetAreaAustraliaTips, value); }
        }

        private bool _IsNotMeetTarget_Marker = false;
        public bool IsNotMeetTarget_Marker {
            get { return _IsNotMeetTarget_Marker; }
            set { Set(() => IsNotMeetTarget_Marker, ref _IsNotMeetTarget_Marker, value); }
        }

        private bool _IsNotMeetTarget_Cash = false;
        public bool IsNotMeetTarget_Cash {
            get { return _IsNotMeetTarget_Cash; }
            set { Set(() => IsNotMeetTarget_Cash, ref _IsNotMeetTarget_Cash, value); }
        }

        private bool _IsNotMeetTarget_CNY = false;
        public bool IsNotMeetTarget_CNY {
            get { return _IsNotMeetTarget_CNY; }
            set { Set(() => IsNotMeetTarget_CNY, ref _IsNotMeetTarget_CNY, value); }
        }

        private bool _IsNotMeetTarget_Operate = false;
        public bool IsNotMeetTarget_Operate {
            get { return _IsNotMeetTarget_Operate; }
            set { Set(() => IsNotMeetTarget_Operate, ref _IsNotMeetTarget_Operate, value); }
        }

        private bool _IsNotMeetTargetRetentionRatio = false;
        public bool IsNotMeetTargetRetentionRatio {
            get { return _IsNotMeetTargetRetentionRatio; }
            set { Set(() => IsNotMeetTargetRetentionRatio, ref _IsNotMeetTargetRetentionRatio, value); }
        }

        private bool _IsNotMeetTargetRollingMultiple = false;
        public bool IsNotMeetTargetRollingMultiple {
            get { return _IsNotMeetTargetRollingMultiple; }
            set { Set(() => IsNotMeetTargetRollingMultiple, ref _IsNotMeetTargetRollingMultiple, value); }
        }

        private bool _IsNotMeetTargetBookingAgentRatio = false;
        public bool IsNotMeetTargetBookingAgentRatio {
            get { return _IsNotMeetTargetBookingAgentRatio; }
            set { Set(() => IsNotMeetTargetBookingAgentRatio, ref _IsNotMeetTargetBookingAgentRatio, value); }
        }

        private bool _IsNotMeetTargetTotalOverSeaRolling = false;
        public bool IsNotMeetTargetTotalOverSeaRolling {
            get { return _IsNotMeetTargetTotalOverSeaRolling; }
            set { Set(() => IsNotMeetTargetTotalOverSeaRolling, ref _IsNotMeetTargetTotalOverSeaRolling, value); }
        }

        private bool _IsNotMeetTargetTotalForeignTourCnt = false;
        public bool IsNotMeetTargetTotalForeignTourCnt {
            get { return _IsNotMeetTargetTotalForeignTourCnt; }
            set { Set(() => IsNotMeetTargetTotalForeignTourCnt, ref _IsNotMeetTargetTotalForeignTourCnt, value); }
        }

        private bool _IsNotMeetTargetCurrentMonthNewAgentCnt = false;
        public bool IsNotMeetTargetCurrentMonthNewAgentCnt {
            get { return _IsNotMeetTargetCurrentMonthNewAgentCnt; }
            set { Set(() => IsNotMeetTargetCurrentMonthNewAgentCnt, ref _IsNotMeetTargetCurrentMonthNewAgentCnt, value); }
        }

        private bool _IsNotMeetTargetCurrentMonthNewAgentRolling = false;
        public bool IsNotMeetTargetCurrentMonthNewAgentRolling {
            get { return _IsNotMeetTargetCurrentMonthNewAgentRolling; }
            set { Set(() => IsNotMeetTargetCurrentMonthNewAgentRolling, ref _IsNotMeetTargetCurrentMonthNewAgentRolling, value); }
        }

        private bool _IsNotMeetTargetCurrentMonthNewMarkerAgentCnt = false;
        public bool IsNotMeetTargetCurrentMonthNewMarkerAgentCnt {
            get { return _IsNotMeetTargetCurrentMonthNewMarkerAgentCnt; }
            set { Set(() => IsNotMeetTargetCurrentMonthNewMarkerAgentCnt, ref _IsNotMeetTargetCurrentMonthNewMarkerAgentCnt, value); }
        }


        private bool _IsNotMeetTargetRollingAgentCnt = false;
        public bool IsNotMeetTargetRollingAgentCnt {
            get { return _IsNotMeetTargetRollingAgentCnt; }
            set { Set(() => IsNotMeetTargetRollingAgentCnt, ref _IsNotMeetTargetRollingAgentCnt, value); }
        }

        private bool _IsNotMeetTargetMarkerAgentCnt = false;
        public bool IsNotMeetTargetMarkerAgentCnt {
            get { return _IsNotMeetTargetMarkerAgentCnt; }
            set { Set(() => IsNotMeetTargetMarkerAgentCnt, ref _IsNotMeetTargetMarkerAgentCnt, value); }
        }

        private bool _IsNotMeetTargetOperateAgentCnt = false;
        public bool IsNotMeetTargetOperateAgentCnt {
            get { return _IsNotMeetTargetOperateAgentCnt; }
            set { Set(() => IsNotMeetTargetOperateAgentCnt, ref _IsNotMeetTargetOperateAgentCnt, value); }
        }

        private bool _IsNotMeetTargetCNYAgentCnt = false;
        public bool IsNotMeetTargetCNYAgentCnt {
            get { return _IsNotMeetTargetCNYAgentCnt; }
            set { Set(() => IsNotMeetTargetCNYAgentCnt, ref _IsNotMeetTargetCNYAgentCnt, value); }
        }

        private bool _IsNotMeetTargetAandBAgentCnt = false;
        public bool IsNotMeetTargetAandBAgentCnt {
            get { return _IsNotMeetTargetAandBAgentCnt; }
            set { Set(() => IsNotMeetTargetAandBAgentCnt, ref _IsNotMeetTargetAandBAgentCnt, value); }
        }

        private bool _IsNotMeetTargetTotalRollingTelAgentCnt = false;
        public bool IsNotMeetTargetTotalRollingTelAgentCnt {
            get { return _IsNotMeetTargetTotalRollingTelAgentCnt; }
            set { Set(() => IsNotMeetTargetTotalRollingTelAgentCnt, ref _IsNotMeetTargetTotalRollingTelAgentCnt, value); }
        }

        private bool _IsNotMeetTargetTotalTelebetAgentCnt = false;
        public bool IsNotMeetTargetTotalTelebetAgentCnt {
            get { return _IsNotMeetTargetTotalTelebetAgentCnt; }
            set { Set(() => IsNotMeetTargetTotalTelebetAgentCnt, ref _IsNotMeetTargetTotalTelebetAgentCnt, value); }
        }

        private bool _IsNotMeetTargetTotalRolling = false;
        public bool IsNotMeetTargetTotalRolling {
            get { return _IsNotMeetTargetTotalRolling; }
            set { Set(() => IsNotMeetTargetTotalRolling, ref _IsNotMeetTargetTotalRolling, value); }
        }

        private bool _IsNotMeetTargetTotalRollingTel = false;
        public bool IsNotMeetTargetTotalRollingTel {
            get { return _IsNotMeetTargetTotalRollingTel; }
            set { Set(() => IsNotMeetTargetTotalRollingTel, ref _IsNotMeetTargetTotalRollingTel, value); }
        }

        private bool _IsNotMeetTargetTotalRollingTelebet = false;
        public bool IsNotMeetTargetTotalRollingTelebet {
            get { return _IsNotMeetTargetTotalRollingTelebet; }
            set { Set(() => IsNotMeetTargetTotalRollingTelebet, ref _IsNotMeetTargetTotalRollingTelebet, value); }
        }

        private bool _IsNotMeetTargetAreaMacau = false;
        public bool IsNotMeetTargetAreaMacau {
            get { return _IsNotMeetTargetAreaMacau; }
            set { Set(() => IsNotMeetTargetAreaMacau, ref _IsNotMeetTargetAreaMacau, value); }
        }

        private bool _IsNotMeetTargetAreaPhilippines = false;
        public bool IsNotMeetTargetAreaPhilippines {
            get { return _IsNotMeetTargetAreaPhilippines; }
            set { Set(() => IsNotMeetTargetAreaPhilippines, ref _IsNotMeetTargetAreaPhilippines, value); }
        }

        private bool _IsNotMeetTargetAreaKorea = false;
        public bool IsNotMeetTargetAreaKorea {
            get { return _IsNotMeetTargetAreaKorea; }
            set { Set(() => IsNotMeetTargetAreaKorea, ref _IsNotMeetTargetAreaKorea, value); }
        }

        private bool _IsNotMeetTargetAreaVietnam = false;
        public bool IsNotMeetTargetAreaVietnam {
            get { return _IsNotMeetTargetAreaVietnam; }
            set { Set(() => IsNotMeetTargetAreaVietnam, ref _IsNotMeetTargetAreaVietnam, value); }
        }

        private bool _IsNotMeetTargetAreaAustralia = false;
        public bool IsNotMeetTargetAreaAustralia {
            get { return _IsNotMeetTargetAreaAustralia; }
            set { Set(() => IsNotMeetTargetAreaAustralia, ref _IsNotMeetTargetAreaAustralia, value); }
        }
        #endregion
        public override void Preload() {

            if (ParamIn.bData is MDTopAccountModel) {
                TopAccountData = (MDTopAccountModel)ParamIn.bData;
            }
        }


        private void SetToolTips() {



            IsNotMeetTarget_Marker = (TopAccountData.TargetRollingMarker != 0 && TopAccountData.TargetRollingMarker > TopAccountData.TotalRollingMarker);
            IsNotMeetTarget_Cash = (TopAccountData.TargetRollingCash != 0 && TopAccountData.TargetRollingCash > TopAccountData.TotalRollingCash);
            IsNotMeetTarget_Operate = (TopAccountData.TargetRollingOperate != 0 && TopAccountData.TargetRollingOperate > TopAccountData.TotalRollingOperate);
            IsNotMeetTarget_CNY = (TopAccountData.TargetRollingCNY != 0 && TopAccountData.TargetRollingCNY > TopAccountData.TotalRollingCNY);

            IsNotMeetTargetRollingMultiple = (TopAccountData.TargetRollingMultiple != 0 && TopAccountData.TargetRollingMultiple > TopAccountData.tmpRollingMultiple);
            IsNotMeetTargetTotalOverSeaRolling = (TopAccountData.TargetTotalOverseaRolling != 0 && TopAccountData.TargetTotalOverseaRolling > TopAccountData.TotalOverSeaRolling);
            IsNotMeetTargetTotalForeignTourCnt = (TopAccountData.TargetTotalForeignTourCnt != 0 && TopAccountData.TargetTotalForeignTourCnt > TopAccountData.TotalForeignTourCnt);
            IsNotMeetTargetCurrentMonthNewAgentCnt = (TopAccountData.TargetCurrentMonthNewAgentCnt != 0 && TopAccountData.TargetCurrentMonthNewAgentCnt > TopAccountData.CurrentMonthNewAgentCnt);
            IsNotMeetTargetCurrentMonthNewAgentRolling = (TopAccountData.TargetCurrentMonthNewAgentRolling != 0 && TopAccountData.TargetCurrentMonthNewAgentRolling > TopAccountData.CurrentMonthNewAgentRolling);
            IsNotMeetTargetCurrentMonthNewMarkerAgentCnt = (TopAccountData.TargetCurrentMonthNewMarkerAgentCnt != 0 && TopAccountData.TargetCurrentMonthNewMarkerAgentCnt > TopAccountData.CurrentMonthNewMarkerAgentCnt);
            IsNotMeetTargetRetentionRatio = (TopAccountData.TargetRetentionRatio != 0 && TopAccountData.TargetRetentionRatio > TopAccountData.RetentionRatio);
            IsNotMeetTargetBookingAgentRatio = (TopAccountData.TargetBookingAgentRatio != 0 && TopAccountData.TargetBookingAgentRatio > TopAccountData.BookingAgentRatio);

            IsNotMeetTargetRollingAgentCnt = (TopAccountData.TargetRollingAgentCnt != 0 && TopAccountData.TargetRollingAgentCnt > TopAccountData.GroupTotalRollingCnt);
            IsNotMeetTargetMarkerAgentCnt = (TopAccountData.TargetMarkerAgentCnt != 0 && TopAccountData.TargetMarkerAgentCnt > TopAccountData.TotalMarkerAgentCnt);
            IsNotMeetTargetOperateAgentCnt = (TopAccountData.TargetOperateAgentCnt != 0 && TopAccountData.TargetOperateAgentCnt > TopAccountData.TotalRollingOperateCnt);
            IsNotMeetTargetCNYAgentCnt = (TopAccountData.TargetCNYAgentCnt != 0 && TopAccountData.TargetCNYAgentCnt > TopAccountData.TotalRollingCNYCnt);
            IsNotMeetTargetAandBAgentCnt = (TopAccountData.TargetAandBAgentCnt != 0 && TopAccountData.TargetAandBAgentCnt > TopAccountData.TotalRolling_AandBAgentCnt);
            //IsNotMeetTargetTotalRollingTelAgentCnt = (TopAccountData.TargetTotalRollingTelAgentCnt != 0 && TopAccountData.TargetTotalRollingTelAgentCnt > TopAccountData.Product_Rolling_TelCnt);
            //IsNotMeetTargetTotalTelebetAgentCnt = (TopAccountData.TargetTotalTelebetAgentCnt != 0 && TopAccountData.TargetTotalTelebetAgentCnt > TopAccountData.TotalRolling_TelebetCnt);


            IsNotMeetTargetTotalRolling = (TopAccountData.TargetTotalRolling != 0 && TopAccountData.TargetTotalRolling > TopAccountData.GroupTotalRolling);
            //IsNotMeetTargetTotalRollingTel = (TopAccountData.TargetTotalRollingTel != 0 && TopAccountData.TargetTotalRollingTel > TopAccountData.Product_Rolling_Tel);
            //IsNotMeetTargetTotalRollingTelebet = (TopAccountData.TargetTotalRollingTelebet != 0 && TopAccountData.TargetTotalRollingTelebet > TopAccountData.TotalRolling_Telebet);

            IsNotMeetTargetAreaMacau = (TopAccountData.TargetAreaMacau != 0 && TopAccountData.TargetAreaMacau > TopAccountData.Area_MacauCnt);
            IsNotMeetTargetAreaPhilippines = (TopAccountData.TargetAreaPhilippines != 0 && TopAccountData.TargetAreaPhilippines > TopAccountData.Area_PhilippinesCnt);
            IsNotMeetTargetAreaKorea = (TopAccountData.TargetAreaKorea != 0 && TopAccountData.TargetAreaKorea > TopAccountData.Area_KoreaCnt);
            IsNotMeetTargetAreaVietnam = (TopAccountData.TargetAreaVietnam != 0 && TopAccountData.TargetAreaVietnam > TopAccountData.Area_VietnamCnt);
            IsNotMeetTargetAreaAustralia = (TopAccountData.TargetAreaAustralia != 0 && TopAccountData.TargetAreaAustralia > TopAccountData.Area_AustraliaCnt);



            TargetRollingMarkerTips = (IsAgentTeam ? Lang.txtTargetRollingReturnM : Lang.txtTargetRollingMarker) + "\n"
                       + (TopAccountData.TargetRollingMarker / 100000000).ToString() + Lang.hundredm; // 代理組 : 已回M轉碼數(億), TOTAL_ROLLING_RETURNM; 玩家組 : 總轉碼數(億) M+現, TOTAL_ROLLING_MARKER;
            TargetRollingCashTips = Lang.txtTargetRollingCash + "\n"
                + (TopAccountData.TargetRollingCash / 100000000).ToString() + Lang.hundredm;
            TargetRollingOperateTips = Lang.txtTargetRollingOperate + "\n"
                + (TopAccountData.TargetRollingOperate / 100000000).ToString() + Lang.hundredm;
            TargetRollingCNYTips = Lang.txtTargetRollingCNY + "\n"
                + (TopAccountData.TargetRollingCNY / 100000000).ToString() + Lang.hundredm;
            TargetRollingMultipleTips = Lang.txtTargetRollingMultiple + "\n"
                + (TopAccountData.TargetRollingMultiple / 100000000).ToString() + Lang.hundredm;

            TargetRollingMultipleTips = Lang.txtTargetRollingMultiple + "\n"
                + (TopAccountData.TargetRollingMultiple / 100000000).ToString() + Lang.hundredm;
            TargetTotalOverSeaRollingTips = Lang.txtTargetTotalOverSeaRolling + "\n"
                + (TopAccountData.TargetTotalOverseaRolling / 100000000).ToString() + Lang.hundredm;
            TargetTotalForeignTourCntTips = Lang.txtTargetTotalForeignTourCnt + "\n"
                + (TopAccountData.TargetTotalForeignTourCnt).ToString();
            TargetCurrentMonthNewAgentCntTips = Lang.txtTargetCurrentMonthNewAgentCnt + "\n"
                + (TopAccountData.TargetCurrentMonthNewAgentCnt).ToString();
            TargetCurrentMonthNewAgentRollingTips = Lang.txtTargetCurrenMonthtNewAgentRolling + "\n"
                + (TopAccountData.TargetCurrentMonthNewAgentRolling).ToString();
            TargetCurrentMonthNewMarkerAgentCntTips = Lang.txtTargetCurrentMonthNewMarkerAgentCnt + "\n"
                + (TopAccountData.TargetCurrentMonthNewMarkerAgentCnt).ToString();
            TargetRetentionRatioTips = Lang.txtTargetRetentionRatio + "\n"
                + (TopAccountData.TargetRetentionRatio).ToString();
            TargetBookingAgentRatioTips = Lang.txtTargetBookingAgentRatio + "\n"
                + (TopAccountData.TargetBookingAgentRatio).ToString();



            TargetRollingAgentCntTips = Lang.txtTarget + Lang.txtCompTotalRollingAccount + Lang.txtNumberCount + "\n"
               + (TopAccountData.TargetRollingAgentCnt).ToString();


            TargetMarkerAgentCntTips = Lang.txtTarget + Lang.txtCompTotalMarkerAccount + Lang.txtNumberCount + "\n"
               + (TopAccountData.TargetMarkerAgentCnt).ToString();

            TargetOperateAgentCntTips = Lang.txtTarget + Lang.txtOperateAccount + Lang.txtNumberCount + "\n"
               + (TopAccountData.TargetOperateAgentCnt).ToString();

            TargetCNYAgentCntTips = Lang.txtTarget + Lang.txtCNYAccount + Lang.txtNumberCount + "\n"
               + (TopAccountData.TargetCNYAgentCnt).ToString();

            TargetAandBAgentCntTips = Lang.txtTarget + Lang.txtABAccount + Lang.txtNumberCount + "\n"
               + (TopAccountData.TargetAandBAgentCnt).ToString();

            //TargetTotalRollingTelAgentCntTips = Lang.txtTarget + Lang.wTelbCustomerID + Lang.txtNumberCount + "\n"
            //   + (TopAccountData.TargetTotalRollingTelAgentCnt).ToString();

            //TargetTotalTelebetAgentCntTips = Lang.txtTarget + Lang.txteTelbetAccount + Lang.txtNumberCount + "\n"
            //   + (TopAccountData.TargetTotalTelebetAgentCnt).ToString();

            TargetTotalRollingTips = Lang.txtTarget + Lang.txtCompTotalRolling + Lang.txtNumberCount + "\n"
                + (TopAccountData.TargetTotalRolling / 100000000).ToString() + Lang.hundredm;

            //TargetTotalRollingTelTips = Lang.txtTarget + Lang.txtTelbetRolling + Lang.txtNumberCount + "\n"
            //    + (TopAccountData.TargetTotalRollingTel / 100000000).ToString() + Lang.hundredm;

            //TargetTotalRollingTelebetTips = Lang.txtTarget + Lang.txteTelbetRolling + Lang.txtNumberCount + "\n"
            //    + (TopAccountData.TargetTotalRollingTelebet / 100000000).ToString() + Lang.hundredm;

            TargetAreaMacauTips = Lang.txtTarget + Lang.txtMacau + Lang.txtNumberCount + "\n"
               + (TopAccountData.TargetAreaMacau).ToString();

            TargetAreaPhilippinesTips = Lang.txtTarget + Lang.txtPhilippines + Lang.txtNumberCount + "\n"
               + (TopAccountData.TargetAreaPhilippines).ToString();

            TargetAreaKoreaTips = Lang.txtTarget + Lang.txtKorea + Lang.txtNumberCount + "\n"
                           + (TopAccountData.TargetAreaKorea).ToString();

            TargetAreaVietnamTips = Lang.txtTarget + Lang.txtVietnam + Lang.txtNumberCount + "\n"
                           + (TopAccountData.TargetAreaVietnam).ToString();

            TargetAreaAustraliaTips = Lang.txtTarget + Lang.txtAustralia + Lang.txtNumberCount + "\n"
                           + (TopAccountData.TargetAreaAustralia).ToString();



        }
    }
}
