using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;

namespace RollsMary.Base.ViewModel.UserControls.CRMBar {
    public class UcCRMBarAgentConsumptionViewModel : ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMBarAgentConsumptionViewModel>(TypeKey);
        }
        #region private properties

        private Service.BaseRepository __repository = new Service.BaseRepository();
        private AuthorizedModel __Authorized = null;
        public RelayCommand<object> ShowDtl_Command { get; private set; }
        #endregion private properties
        public UcCRMBarAgentConsumptionViewModel() {
            ShowDtl_Command = new RelayCommand<object>((param) => Check_Detail(param as string));
            wTitle = Lang.txtConsumption;
            wTitleImage = "/RollsMary.Share;Component/Resources/images/CRMBarImage/icn-consume@2x.png";
        }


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

        private decimal? __CompAmount;
        public decimal? CompAmount {
            get { return __CompAmount; }
            set {
                Set(() => CompAmount, ref __CompAmount, value);
            }
        }

        private decimal? __ThisMthCompAmount;
        public decimal? ThisMthCompAmount {
            get { return __ThisMthCompAmount; }
            set {
                Set(() => ThisMthCompAmount, ref __ThisMthCompAmount, value);
            }
        }

        private bool __IsShowTab = false;
        public bool IsShowTab { get { return __IsShowTab; } set { Set(() => IsShowTab, ref __IsShowTab, value); } }
        #endregion getters and setters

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
                    string _crmBarFunctionCd = "CRMBAR_CONSUMPTION";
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
                case "CRMBAR_CONSUMPTION":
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
                GetSuggestCompAmount(pAgentCodeIn, DateTime.Now.ToString("yyyyMM"));
                //GetAgentSchedule(pAgentCodeIn);
            }
        }

        private async void GetSuggestCompAmount(string pAgentCodeIn, string pYearMth) {
            IsBusy = true;
            //GetAgentPerformance
            GetSuggestCompAmountRt _rt = new GetSuggestCompAmountRt() {
                AgentCodeIn = pAgentCodeIn,
                YearMth = pYearMth
            };
            try {
                GetAgentSuggestCompAmountRp _rtn = await __repository.GetSuggestCompAmountAsync(_rt);

                if (_rtn != null) {
                    CompAmount = _rtn.CompAmount;
                    ThisMthCompAmount = _rtn.ThisMthCompAmount;
                }
            } catch (Exception ex) {

                ShowMessage(DialogType.Error, ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        #endregion private functions
    }


}
