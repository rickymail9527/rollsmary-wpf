using System;
using System.Collections.Generic;
using System.Windows.Input;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Base.ViewModel.UserControls.CRMBar {
    public class UcCRMBarAgentBenefitToListViewModel : ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMBarAgentBenefitToListViewModel>(TypeKey);
        }

        #region private properties
        //private string __wAuthCName = "";
        //private string __wAgentCodeIn = "";
        //private string __wAuthAgentCodeIn = null;

        private Service.BaseRepository __repository = new Service.BaseRepository();
        private AuthorizedModel __Authorized = null;
        public RelayCommand<object> ShowDtl_Command { get; private set; }
        #endregion private properties

        public UcCRMBarAgentBenefitToListViewModel() {
            ShowDtl_Command = new RelayCommand<object>((param) => Check_Detail(param as string));

            wTitle = Lang.txtBenefitToList;
            wTitleImage = "/RollsMary.Share;Component/Resources/images/CRMBarImage/icn-gift.png";
        }

        #region commands
        //private ICommand __ShowDetailCommand;
        //public ICommand ShowDetailCommand {
        //    get {
        //        if (__ShowDetailCommand == null) {
        //            __ShowDetailCommand = new RelayCommand<HeaderCatModel>(OnShowDetail);
        //        }
        //        return __ShowDetailCommand;
        //    }
        //}

        private ICommand _PopPageCommand;
        public ICommand PopPageCommand {
            get {
                if (_PopPageCommand == null) {
                    _PopPageCommand = new RelayCommand<object>((param) => PopupPage(param));
                }
                return _PopPageCommand;
            }
        }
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


        private bool __IsShowTab = false;
        public bool IsShowTab { get { return __IsShowTab; } set { Set(() => IsShowTab, ref __IsShowTab, value); } }



        private List<GetRecentAgentBenefitsListV2Result> __AgentBenefitToList;
        public List<GetRecentAgentBenefitsListV2Result> AgentBenefitToList {
            get { return __AgentBenefitToList; }
            set {
                Set(() => AgentBenefitToList, ref __AgentBenefitToList, value);
            }
        }
        #endregion

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "CRM_RIGHT_BAR";
        }


        //public async void GetAgentBenefitToList(string pAgentCodeIn) {
        //    if (wAgentCodeIn != pAgentCodeIn)
        //        wAgentCodeIn = pAgentCodeIn;

        //    if (IsShowTab) {
        //        IsBusy = true;
        //        GetAgentCRMBarByKeyRt _rt = new GetAgentCRMBarByKeyRt() {
        //            AgentCodeIn = pAgentCodeIn,
        //            ShowLang = "zh-TW"
        //        };
        //        try {
        //            BenefitToListRp _rtn = await __repository.GetAgentBenefitToListAsync(_rt);
        //            if (_rtn != null) {
        //                AgentBenefitToList = new List<BenefitToList_Data>(_rtn.wData);
        //            }
        //        } catch (Exception ex) {
        //            ShowMessage(DialogType.Error, ex.Message);
        //        } finally {
        //            IsBusy = false;
        //        }
        //    }
        //}

        public async void GetAgentBenefitList(string pAgentCodeIn) {
            if (wAgentCodeIn != pAgentCodeIn)
                wAgentCodeIn = pAgentCodeIn;

            if (IsShowTab) {
                IsBusy = true;
                GetRecentAgentBenefitsListV2Rt _rt = new GetRecentAgentBenefitsListV2Rt() {
                    pAgentCodeIn = pAgentCodeIn
                };
                try {
                    GetRecentAgentBenefitsListV2Rp _rtn = await __repository.GetRecentAgentBenefitsListV2(_rt);
                    if (_rtn != null) {
                        AgentBenefitToList = new List<GetRecentAgentBenefitsListV2Result>(_rtn.wLst);
                    }
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, ex.Message);
                } finally {
                    IsBusy = false;
                }
            }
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
                case "SHOWTAB":
                    AuthorizedModel _Authorized = __Authorized;
                    string _crmBarFunctionCd = "BENEFITTOLIST";
                    Check_ActionCodeProcess("VIEW", null, _crmBarFunctionCd, _Authorized);
                    break;
                default:
                    Show_Detail(DetailTitle);
                    break;
            }
        }
        private void Show_Detail(string DetailTitle) {
            switch (DetailTitle) {
                case "SHOWTAB":
                case "BENEFITTOLIST":
                    IsShowTab = !IsShowTab;
                    if (IsShowTab) {
                        GetAgentBenefitList(wAgentCodeIn);
                    }
                    break;
            }
        }


        private void PopupPage(object pParamList) {
            string _pCountType = (pParamList as object[])[0].ToString();
            GetAgentBenefitsLstResult _pData = (pParamList as object[])[1] as GetAgentBenefitsLstResult;
            if (_pData != null) {
                //禮遇兌換改爲 ImportRid， 因爲改爲從Local取Data了:[SUNERP_Warehouse].[dbo].[AgentBenefits] 
                //兌換時的RowID要改爲原本一熊的， 即ImportRid 2020-08-03
                bool _rtnResult = CreatePopup(typeof(RollsMary.Base.View.Popup.PopupModifyBenefitsView), "POPUPMODIFYBENEFITS", new ModelBase() { bAgentCodeIn = wAgentCodeIn, bRowID = _pData.ImportRid, bType = _pCountType, bMsg = _pData.BenefitTypeName });
                if (_rtnResult) {
                    GetAgentBenefitList(wAgentCodeIn);
                }
            }
        }
        #endregion private functions
    }

}
