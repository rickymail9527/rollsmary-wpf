using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;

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
            wTitleImage = "/RollsMary.Share;Component/Resources/images/CRMBarImage/combined-bag@2x.png";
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

        private ObservableCollection<SUNCRM_GetAgentShoppingRecordResult> __AgentShoppingRecordResultLst;
        public ObservableCollection<SUNCRM_GetAgentShoppingRecordResult> AgentShoppingRecordResultLst {
            get { return __AgentShoppingRecordResultLst; }
            set { Set(() => AgentShoppingRecordResultLst, ref __AgentShoppingRecordResultLst, value); }
        }

        private List<ShoppingRecordModel> __ActiveShoppingRecordList;
        public List<ShoppingRecordModel> ActiveShoppingRecordList {
            get { return __ActiveShoppingRecordList; }
            set {
                Set(() => ActiveShoppingRecordList, ref __ActiveShoppingRecordList, value);
            }
        }

        private List<ShoppingRecordModel> __ClosedShoppingRecordList;
        public List<ShoppingRecordModel> ClosedShoppingRecordList {
            get { return __ClosedShoppingRecordList; }
            set {
                Set(() => ClosedShoppingRecordList, ref __ClosedShoppingRecordList, value);
            }
        }

        private List<SUNCRM_GetAgentShoppingRecordResult> __SubCatList;
        public List<SUNCRM_GetAgentShoppingRecordResult> SubCatList {
            get { return __SubCatList; }
            set {
                Set(() => SubCatList, ref __SubCatList, value);
            }
        }

        private List<SUNCRM_GetAgentPreferenceAndInterestResult> __DetailLst;
        public List<SUNCRM_GetAgentPreferenceAndInterestResult> DetailLst {
            get { return __DetailLst; }
            set { Set(() => DetailLst, ref __DetailLst, value); }
        }

        private bool __IsShowTab = false;
        public bool IsShowTab { get { return __IsShowTab; } set { Set(() => IsShowTab, ref __IsShowTab, value); } }


        #endregion

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "CRM_RIGHT_BAR";
        }

        //public async void GetAgentGiftToList(string pAgentCodeIn) {
        //    if (wAgentCodeIn != pAgentCodeIn)
        //        wAgentCodeIn = pAgentCodeIn;

        //    if (IsShowTab) {
        //        IsBusy = true;
        //        GetAgentCRMBarByKeyRt _rt = new GetAgentCRMBarByKeyRt() {
        //            AgentCodeIn = pAgentCodeIn,
        //            ShowLang = "zh-TW"
        //        };
        //        try {
        //            GetAgentShoppingRecordRp _rtn = await __repository.GetAgentShoppingRecordAsync(_rt);
        //            if (_rtn.wData != null) {
        //                ObservableCollection<SUNCRM_GetAgentShoppingRecordResult> __AgentShoppingRecordResultLst = new ObservableCollection<SUNCRM_GetAgentShoppingRecordResult>(_rtn.wData);
        //                ActiveShoppingRecordList = __AgentShoppingRecordResultLst.Where(s => s.wStatus != "CANCELLED" && s.wStatus != "COMPLETED").Select(s => new ShoppingRecordModel() {
        //                    wItemName = s.wItemName,
        //                    wOrderDateTime = s.wUpdDt,
        //                    //wPurchaseOrderNo = s.wPurchaseOrderNo,
        //                    wQty = s.wQty,
        //                    wStatus = s.wStatus,
        //                    wUpdByName = s.wUpdByName,
        //                    wUpdDt = s.wUpdDt,
        //                    wWarehouseName = s.wWarehouseName
        //                }).ToList();


        //                ActiveShoppingRecordList = GetAgentShoppingRecordSet1(__AgentShoppingRecordResultLst.Where(s => s.wStatus != "CANCELLED" && s.wStatus != "COMPLETED").ToList());


        //            }
        //        } catch (Exception ex) {
        //            ShowMessage(DialogType.Error, ex.Message);
        //        } finally {
        //            IsBusy = false;
        //        }
        //    }
        //}

        public async void GetAgentBenefitToList(string pAgentCodeIn) {
            if (wAgentCodeIn != pAgentCodeIn)
                wAgentCodeIn = pAgentCodeIn;

            if (IsShowTab) {
                IsBusy = true;
                GetAgentCRMBarByKeyRt _rt = new GetAgentCRMBarByKeyRt() {
                    AgentCodeIn = pAgentCodeIn,
                    ShowLang = "zh-TW"
                };
                try {
                    BenefitToListRp _rtn = await __repository.GetAgentBenefitToListAsync(_rt);
                    if (_rtn != null) {
                        ObservableCollection<BenefitToList_Data> AgentBenefitToList = new ObservableCollection<BenefitToList_Data>(_rtn.BenefitToList_Data);
                    }
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, ex.Message);
                } finally {
                    IsBusy = false;
                }
            }
        }


        //private List<ShoppingRecordModel> GetAgentShoppingRecordSet1(List<SUNCRM_GetAgentShoppingRecordResult> rst) {
        //    List<ShoppingRecordModel> lst = new List<ShoppingRecordModel>();

        //    var wMainCatLst = rst.Select
        //        (x => new {
        //            x.wPurchaseDateTime,
        //            x.wPurchaseLotNo,
        //            x.wWarehouseName,
        //            x.wStatus,
        //            x.wUpdDt,
        //            x.wUpdByName
        //        }).Distinct().ToList();

        //    foreach (var item in wMainCatLst) {


        //        lst.Add(new ShoppingRecordModel {

        //            wOrderDateTime = item.wPurchaseDateTime,
        //            wWarehouseName = item.wWarehouseName,
        //            //wPurchaseOrderNo = item.wPurchaseLotNo,
        //            wStatus = item.wStatus,
        //            wUpdByName = item.wUpdByName,
        //            wUpdDt = item.wUpdDt
        //        });

        //    }

        //    return lst;
        //}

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
                    string _crmBarFunctionCd = "CRMBAR_MEETUP";//BENEFITTOLIST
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
                case "CRMBAR_MEETUP":
                    IsShowTab = !IsShowTab;
                    if (IsShowTab) {
                        // GetAgentGiftToList(wAgentCodeIn);
                        GetAgentBenefitToList(wAgentCodeIn);
                    }
                    break;
            }
        }

        #endregion private functions
    }

    //public class BenefitToLisModel {
    //    public long id { get; set; }
    //    public string user_condition_name { get; set; }// 戶口身份
    //    public string user_condition_value { get; set; }// 戶口身份代碼
    //    public string benefit_category { get; set; }//禮遇類別，Booking 為預訂類型，Gift 為禮物
    //    public string benefit_type_name { get; set; }// 禮遇名稱
    //    public string benefit_type_icon_url { get; set; } // 禮遇小圖標
    //    public int count_total { get; set; }// 禮遇總數量
    //    public int count_unused { get; set; }// 未使用數量
    //    public int count_exchanging { get; set; }// 預訂中數量
    //    public int count_exchanged { get; set; } // 已兌換數量
    //    public int count_cancelled { get; set; }// 已取消數量
    //}
}
