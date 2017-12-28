using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Linq;

namespace RollsMary.Base.ViewModel.UserControls.CRMBar {
    public class UcCRMBarAgentCreditCommisionViewModel : ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMBarAgentScheduleViewModel>(TypeKey);
        }
        #region private properties

        private Service.BaseRepository __repository = new Service.BaseRepository();
        private AuthorizedModel __Authorized = null;
        public RelayCommand<object> ShowDtl_Command { get; private set; }
        #endregion private properties
        public UcCRMBarAgentCreditCommisionViewModel() {
            ShowDtl_Command = new RelayCommand<object>((param) => Check_Detail(param as string));


            wTitle = Lang.txtCreditCommision;
            wTitleImage = "/RollsMary.Share;Component/Resources/images/CRMBarImage/CRMBarCredit.png";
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

        private string _ConditionColor;
        public string ConditionColor {
            get { return _ConditionColor; }
            set {
                Set(() => ConditionColor, ref _ConditionColor, value);
            }
        }

        private string _ConditionStr;
        public string ConditionStr {
            get { return _ConditionStr; }
            set {
                Set(() => ConditionStr, ref _ConditionStr, value);
            }
        }

        private string _wIOUContractNo;
        public string wIOUContractNo {
            get { return _wIOUContractNo; }
            set {
                Set(() => wIOUContractNo, ref _wIOUContractNo, value);
            }
        }

        private bool __IsShowTab = false;
        public bool IsShowTab { get { return __IsShowTab; } set { Set(() => IsShowTab, ref __IsShowTab, value); } }


        private SUNCRM_GetAgentCreditResult _AgentCreditList;
        public SUNCRM_GetAgentCreditResult AgentCreditList {
            get { return _AgentCreditList; }
            set {
                Set(() => AgentCreditList, ref _AgentCreditList, value);
            }
        }


        #endregion

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            //FunctionCd = "UCAGENTAUTH";
        }
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                default:
                    //__Authorized = Authorized;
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
                    string _crmBarFunctionCd = "CRMBAR_CREDITCOMMISSION";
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
                case "CRMBAR_CREDITCOMMISSION":
                    IsShowTab = !IsShowTab;
                    if (IsShowTab) {
                        GetAgentCredit(wAgentCodeIn);
                        GetIOUContractNo(wAgentCodeIn);
                    }
                    break;





            }
        }
        public void LoadData(string pAgentCodeIn) {
            // this.wAgentCodeIn = pAgentCodeIn;
            // GetAgentAgentScheduleTable(pAgentCodeIn);
            //GetAgentAgentSchedule(pAgentCodeIn);
        }

        public async void GetIOUContractNo(string pAgentCodeIn) {
            GetAgentProfileRp _rtn = await __repository.GetAgentProfileAsync(new GetAgentCRMBarByKeyRt {
                AgentCodeIn = pAgentCodeIn
            });

            if (_rtn.wData != null) {
                wIOUContractNo = _rtn.wData.wIOUContractNo;
            }
        }

        public async void GetAgentCredit(string pAgentCodeIn) {
            if (wAgentCodeIn != pAgentCodeIn)
                wAgentCodeIn = pAgentCodeIn;

            if (IsShowTab) {
                IsBusy = true;

                try {
                    GetAgentCredit_SUNCRMRp _rtn = await __repository.GetAgentCredit_SUNCRMAsync(new GetAgentCRMBarByKeyRt {
                        AgentCodeIn = pAgentCodeIn
                    });


                    if (_rtn.wData != null) {
                        AgentCreditList = _rtn.wData.ToList().FirstOrDefault();

                        ConditionColor = Share.Global.OptionLst.CommissionConditionTypeLst.Color_Options.Where(x => x.Key == AgentCreditList.wCommCondition).FirstOrDefault().Title;
                        ConditionStr = Share.Global.OptionLst.CommissionConditionTypeLst.Options.Where(x => x.Key == AgentCreditList.wCommCondition).FirstOrDefault().Title;
                    }

                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, ex.Message);

                } finally {
                    IsBusy = false;
                }
            }

        }



        #endregion private functions
    }


}

