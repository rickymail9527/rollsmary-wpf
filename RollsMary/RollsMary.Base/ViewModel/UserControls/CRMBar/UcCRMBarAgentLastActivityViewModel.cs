using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.ComponentModel;
using System.Linq;
using System.Windows;


namespace RollsMary.Base.ViewModel.UserControls.CRMBar {
    public class UcCRMBarAgentLastActivityViewModel : ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMBarAgentLastActivityViewModel>(TypeKey);
        }

        #region private properties

        private Service.BaseRepository __repository = new Service.BaseRepository();
        private AuthorizedModel __Authorized = null;
        public RelayCommand<object> ShowDtl_Command { get; private set; }
        #endregion private properties

        public UcCRMBarAgentLastActivityViewModel() {
            ShowDtl_Command = new RelayCommand<object>((param) => Check_Detail(param as string));

            wTitle = Lang.txtAccountAnalysis;
            wTitleImage = "/RollsMary.Share;Component/Resources/images/CRMBarImage/agent-data.png";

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

        private SUNCRM_GetAgentLastActivityResult __AgentLastActivity;
        public SUNCRM_GetAgentLastActivityResult AgentLastActivity {
            get { return __AgentLastActivity; }
            set {
                Set(() => AgentLastActivity, ref __AgentLastActivity, value);
            }
        }

        private DateTime? __wLastTranDt;
        public DateTime? wLastTranDt {
            get { return __wLastTranDt; }
            set {
                Set(() => wLastTranDt, ref __wLastTranDt, value);
            }
        }

        private string __wLastTranAction_Title;
        public string wLastTranAction_Title {
            get { return __wLastTranAction_Title; }
            set {
                Set(() => wLastTranAction_Title, ref __wLastTranAction_Title, value);
            }
        }

        private string __wLastTranAction_TextColor;
        public string wLastTranAction_TextColor {
            get { return __wLastTranAction_TextColor; }
            set {
                Set(() => wLastTranAction_TextColor, ref __wLastTranAction_TextColor, value);
            }
        }

        private string __wLastTranAction_BGColor;
        public string wLastTranAction_BGColor {
            get { return __wLastTranAction_BGColor; }
            set {
                Set(() => wLastTranAction_BGColor, ref __wLastTranAction_BGColor, value);
            }
        }

        private DateTime? __wLastCheckinDt;
        public DateTime? wLastCheckinDt {
            get { return __wLastCheckinDt; }
            set {
                Set(() => wLastCheckinDt, ref __wLastCheckinDt, value);
            }
        }

        private int __wLastCheckinDays;
        public int wLastCheckinDays {
            get { return __wLastCheckinDays; }
            set {
                Set(() => wLastCheckinDays, ref __wLastCheckinDays, value);
            }
        }

        private decimal __wLastCheckinAmtHKD;
        public decimal wLastCheckinAmtHKD {
            get { return __wLastCheckinAmtHKD; }
            set {
                Set(() => wLastCheckinAmtHKD, ref __wLastCheckinAmtHKD, value);
            }
        }

        private decimal __wLastCheckinWinLossHKD;
        public decimal wLastCheckinWinLossHKD {
            get { return __wLastCheckinWinLossHKD; }
            set {
                Set(() => wLastCheckinWinLossHKD, ref __wLastCheckinWinLossHKD, value);
            }
        }

        private int __wCRMCompTimes;
        public int wCRMCompTimes {
            get { return __wCRMCompTimes; }
            set {
                Set(() => wCRMCompTimes, ref __wCRMCompTimes, value);
            }
        }

        private decimal __wCRMCompAmtHKD;
        public decimal wCRMCompAmtHKD {
            get { return __wCRMCompAmtHKD; }
            set {
                Set(() => wCRMCompAmtHKD, ref __wCRMCompAmtHKD, value);
            }
        }

        private int __wDWTimesLastYear;
        public int wDWTimesLastYear {
            get { return __wDWTimesLastYear; }
            set {
                Set(() => wDWTimesLastYear, ref __wDWTimesLastYear, value);
            }
        }

        private int __wCheckinTimesLastYear;
        public int wCheckinTimesLastYear {
            get { return __wCheckinTimesLastYear; }
            set {
                Set(() => wCheckinTimesLastYear, ref __wCheckinTimesLastYear, value);
            }
        }

        private decimal __wRollingHKDLastYear;
        public decimal wRollingHKDLastYear {
            get { return __wRollingHKDLastYear; }
            set {
                Set(() => wRollingHKDLastYear, ref __wRollingHKDLastYear, value);
            }
        }

        private int __wCheckinTimesAll;
        public int wCheckinTimesAll {
            get { return __wCheckinTimesAll; }
            set {
                Set(() => wCheckinTimesAll, ref __wCheckinTimesAll, value);
            }
        }

        private decimal __wRollingHKDAll;
        public decimal wRollingHKDAll {
            get { return __wRollingHKDAll; }
            set {
                Set(() => wRollingHKDAll, ref __wRollingHKDAll, value);
            }
        }

        private decimal __wWinLossHKDLastYear;
        public decimal wWinLossHKDLastYear {
            get { return __wWinLossHKDLastYear; }
            set {
                Set(() => wWinLossHKDLastYear, ref __wWinLossHKDLastYear, value);
            }
        }

        private decimal __wWinLossHKDAll;
        public decimal wWinLossHKDAll {
            get { return __wWinLossHKDAll; }
            set {
                Set(() => wWinLossHKDAll, ref __wWinLossHKDAll, value);
            }
        }

        private decimal __wLastCheckinRolling;
        public decimal wLastCheckinRolling {
            get { return __wLastCheckinRolling; }
            set {
                Set(() => wLastCheckinRolling, ref __wLastCheckinRolling, value);
            }
        }



        private bool __IsShowAccountData = false;
        public bool IsShowAccountData { get { return __IsShowAccountData; } set { Set(() => IsShowAccountData, ref __IsShowAccountData, value); } }

        private bool __IsShowLastCheckIn = false;
        public bool IsShowLastCheckIn { get { return __IsShowLastCheckIn; } set { Set(() => IsShowLastCheckIn, ref __IsShowLastCheckIn, value); } }

        private Visibility _UnHidenVis = Visibility.Visible;
        public Visibility UnHidenVis { get { return _UnHidenVis; } set { Set(() => UnHidenVis, ref _UnHidenVis, value); } }

        private Visibility _HidenVis = Visibility.Collapsed;
        public Visibility HidenVis { get { return _HidenVis; } set { Set(() => HidenVis, ref _HidenVis, value); } }

        private string _CheckInPanelHeight = "0";
        public string CheckInPanelHeight { get { return _CheckInPanelHeight; } set { Set(() => CheckInPanelHeight, ref _CheckInPanelHeight, value); } }

        private string _ReturnPanelHeight = "0";
        public string ReturnPanelHeight { get { return _ReturnPanelHeight; } set { Set(() => ReturnPanelHeight, ref _ReturnPanelHeight, value); } }

        private UcCRMBarSubHeaderViewModel __UcSubHeaderLastCheckinVM;
        public UcCRMBarSubHeaderViewModel UcSubHeaderLastCheckinVM {
            get {
                if (__UcSubHeaderLastCheckinVM == null) {
                    __UcSubHeaderLastCheckinVM = new UcCRMBarSubHeaderViewModel();
                    __UcSubHeaderLastCheckinVM.wSubTitle = Lang.txtLastCheckin;
                    __UcSubHeaderLastCheckinVM.PropertyChanged += __UcSubHeaderLastCheckinVM_PropertyChanged;
                }
                return __UcSubHeaderLastCheckinVM;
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
                // 個人資料
                case "ACCOUNTDATA":
                    AuthorizedModel _Authorized = __Authorized;
                    string _crmBarFunctionCd = "CRMBAR_ACCOUNTDATA";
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
                case "ACCOUNTDATA":
                case "CRMBAR_ACCOUNTDATA":
                    IsShowAccountData = !IsShowAccountData;
                    if (IsShowAccountData) {

                        GetAgentType(wAgentCodeIn);
                        UnHidenVis = Visibility.Visible;
                        HidenVis = Visibility.Collapsed;
                        ReturnPanelHeight = "150";
                    }
                    break;

                case "LASTCHECKIN":
                    IsShowLastCheckIn = !IsShowLastCheckIn;
                    if (IsShowLastCheckIn) {

                        UnHidenVis = Visibility.Collapsed;
                        HidenVis = Visibility.Visible;
                        CheckInPanelHeight = "100";
                        ReturnPanelHeight = ReturnPanelHeight + CheckInPanelHeight;

                    } else {

                        UnHidenVis = Visibility.Visible;
                        HidenVis = Visibility.Collapsed;
                        CheckInPanelHeight = "0";


                    }
                    break;


            }
        }


        public async void GetAgentType(string pAgentCodeIn) {
            if (wAgentCodeIn != pAgentCodeIn)
                wAgentCodeIn = pAgentCodeIn;

            if (IsShowAccountData) {
                IsBusy = true;

                GetAgentCRMBarByKeyRt _rt = new GetAgentCRMBarByKeyRt() {
                    AgentCodeIn = pAgentCodeIn
                };
                try {
                    GetAgentLastActivityRp _rtn = await __repository.GetAgentLastActivityAsync(_rt);
                    if (_rtn.wData != null) {
                        wCheckinTimesLastYear = _rtn.wData.FirstOrDefault().wCheckinTimesLastYear ?? 0;
                        wCRMCompAmtHKD = _rtn.wData.FirstOrDefault().wCRMCompAmtHKD ?? 0;
                        wCRMCompTimes = _rtn.wData.FirstOrDefault().wCRMCompTimes ?? 0;
                        wDWTimesLastYear = _rtn.wData.FirstOrDefault().wDWTimesLastYear ?? 0;
                        wLastCheckinAmtHKD = _rtn.wData.FirstOrDefault().wLastCheckinAmtHKD ?? 0;
                        wLastCheckinDays = _rtn.wData.FirstOrDefault().wLastCheckinDays ?? 0;
                        wLastCheckinDt = _rtn.wData.FirstOrDefault().wLastCheckinDt;
                        UcSubHeaderLastCheckinVM.wSubTitle2 = wLastCheckinDt == null ? "" : ((DateTime)wLastCheckinDt).ToString(ConstantString.STR_DATEMINUTE);
                        wLastCheckinWinLossHKD = _rtn.wData.FirstOrDefault().wLastCheckinWinLossHKD ?? 0;
                        wLastTranAction_BGColor = _rtn.wData.FirstOrDefault().wLastTranAction_BGColor;
                        wLastTranAction_TextColor = _rtn.wData.FirstOrDefault().wLastTranAction_TextColor;
                        wLastTranAction_Title = _rtn.wData.FirstOrDefault().wLastTranAction_Title;
                        wLastTranDt = _rtn.wData.FirstOrDefault().wLastTranDt;
                        wRollingHKDAll = _rtn.wData.FirstOrDefault().wRollingHKDAll ?? 0;
                        wRollingHKDLastYear = _rtn.wData.FirstOrDefault().wRollingHKDLastYear ?? 0;
                        wCheckinTimesAll = _rtn.wData.FirstOrDefault().wCheckinTimesAll ?? 0;
                        wWinLossHKDAll = _rtn.wData.FirstOrDefault().wWinLossHKDAll ?? 0;
                        wWinLossHKDLastYear = _rtn.wData.FirstOrDefault().wWinLossHKDLastYear ?? 0;
                        wLastCheckinRolling = _rtn.wData.FirstOrDefault().wRollingHKDLastYear ?? 0 / _rtn.wData.FirstOrDefault().wRollingHKDAll ?? 0;

                    }
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, ex.Message);
                } finally {
                    IsBusy = false;
                }
            }
        }
        void __UcSubHeaderLastCheckinVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "IsShowSub":
                    Check_Detail("LASTCHECKIN");
                    break;
            }
        }
        #endregion private functions
    }
}
