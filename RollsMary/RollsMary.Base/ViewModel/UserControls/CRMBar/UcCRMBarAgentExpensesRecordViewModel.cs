using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;

namespace RollsMary.Base.ViewModel.UserControls.CRMBar {
    public class UcCRMBarAgentExpensesRecordViewModel : ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCRMBarAgentExpensesRecordViewModel>(TypeKey);
        }

        #region private properties
        //private string __wAuthCName = "";
        //private string __wAgentCodeIn = "";
        //private string __wAuthAgentCodeIn = null;

        private Service.BaseRepository __repository = new Service.BaseRepository();
        private AuthorizedModel __Authorized = null;
        public RelayCommand<object> ShowDtl_Command { get; private set; }
        #endregion private properties

        public UcCRMBarAgentExpensesRecordViewModel() {
            ShowDtl_Command = new RelayCommand<object>((param) => Check_Detail(param as string));

            wTitle = Lang.txtExpensesRecord;
            wTitleImage = "/RollsMary.Share;Component/Resources/images/CRMBarImage/icn-shopping-bag@2x.png";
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

        private string __wActionCount;
        public string wActiveCount {
            get { return __wActionCount; }
            set {
                Set(() => wActiveCount, ref __wActionCount, value);

                UcSubHeaderActiveExpensesVM.wSubTitle2 = wActiveCount;
            }
        }

        private string __wClosedCount;
        public string wClosedCount {
            get { return __wClosedCount; }
            set {
                Set(() => wClosedCount, ref __wClosedCount, value);
                UcSubHeaderClosedExpensesVM.wSubTitle2 = wClosedCount;
            }
        }

        private UcCRMBarSubHeaderViewModel __UcSubHeaderActiveExpensesVM;
        public UcCRMBarSubHeaderViewModel UcSubHeaderActiveExpensesVM {
            get {
                if (__UcSubHeaderActiveExpensesVM == null) {
                    __UcSubHeaderActiveExpensesVM = new UcCRMBarSubHeaderViewModel();
                    __UcSubHeaderActiveExpensesVM.wSubTitle = Lang.txtActiveExpenses;
                    __UcSubHeaderActiveExpensesVM.wSubTitle2 = "(0)";
                    __UcSubHeaderActiveExpensesVM.PropertyChanged += __UcSubHeaderActiveExpensesVM_PropertyChanged;
                }
                return __UcSubHeaderActiveExpensesVM;
            }
        }

        private UcCRMBarSubHeaderViewModel __UcSubHeaderClosedExpensesVM;
        public UcCRMBarSubHeaderViewModel UcSubHeaderClosedExpensesVM {
            get {
                if (__UcSubHeaderClosedExpensesVM == null) {
                    __UcSubHeaderClosedExpensesVM = new UcCRMBarSubHeaderViewModel();
                    __UcSubHeaderClosedExpensesVM.wSubTitle = Lang.txtClosedExpenses;
                    __UcSubHeaderClosedExpensesVM.wSubTitle2 = "(0)";
                    __UcSubHeaderClosedExpensesVM.PropertyChanged += __UcSubHeaderClosedExpensesVM_PropertyChanged;
                }
                return __UcSubHeaderClosedExpensesVM;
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

        private bool __IsShowActiveExpenses = false;
        public bool IsShowActiveExpenses { get { return __IsShowActiveExpenses; } set { Set(() => IsShowActiveExpenses, ref __IsShowActiveExpenses, value); } }

        private bool __IsShowClosedExpenses = false;
        public bool IsShowClosedExpenses { get { return __IsShowClosedExpenses; } set { Set(() => IsShowClosedExpenses, ref __IsShowClosedExpenses, value); } }
        #endregion

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "CRM_RIGHT_BAR";
        }

        public async void GetAgentShoppingRecord(string pAgentCodeIn) {
            if (wAgentCodeIn != pAgentCodeIn)
                wAgentCodeIn = pAgentCodeIn;

            if (IsShowTab) {

                //IsBusy = true;
                GetAgentCRMBarByKeyRt _rt = new GetAgentCRMBarByKeyRt() {
                    AgentCodeIn = pAgentCodeIn,
                    ShowLang = "zh-TW"
                };
                try {
                    GetAgentShoppingRecordRp _rtn = await __repository.GetAgentShoppingRecordAsync(_rt);
                    if (_rtn.wData != null) {
                        ObservableCollection<SUNCRM_GetAgentShoppingRecordResult> __AgentShoppingRecordResultLst = new ObservableCollection<SUNCRM_GetAgentShoppingRecordResult>(_rtn.wData);
                        //ActiveShoppingRecordList = __AgentShoppingRecordResultLst.Where(s => s.wStatus != "CANCELLED" && s.wStatus != "COMPLETED").Select(s => new ShoppingRecordModel() {
                        //    wItemName = s.wItemName,
                        //    wOrderDateTime = s.wUpdDt,
                        //    //wPurchaseOrderNo = s.wPurchaseOrderNo,
                        //    wQty = s.wQty,
                        //    wStatus = s.wStatus,
                        //    wUpdByName = s.wUpdByName,
                        //    wUpdDt = s.wUpdDt,
                        //    wWarehouseName = s.wWarehouseName
                        //}).ToList();


                        ActiveShoppingRecordList = GetAgentShoppingRecordSet(__AgentShoppingRecordResultLst.Where(s => s.wStatus != "CANCELLED" && s.wStatus != "COMPLETED").ToList());
                        wActiveCount = "(" + ActiveShoppingRecordList.Count + ")";


                        //ClosedShoppingRecordList = __AgentShoppingRecordResultLst.Where(s => s.wStatus == "CANCELLED" || s.wStatus == "COMPLETED").Select(s => new ShoppingRecordModel() {
                        //    wItemName = s.wItemName,
                        //    wOrderDateTime = s.wUpdDt,
                        //    //wPurchaseOrderNo = s.wPurchaseOrderNo,
                        //    wQty = s.wQty,
                        //    wStatus = s.wStatus,
                        //    wUpdByName = s.wUpdByName,
                        //    wUpdDt = s.wUpdDt,
                        //    wWarehouseName = s.wWarehouseName
                        //}).ToList();


                        ClosedShoppingRecordList = GetAgentShoppingRecordSet(__AgentShoppingRecordResultLst.Where(s => s.wStatus == "CANCELLED" || s.wStatus == "COMPLETED").ToList());
                        wClosedCount = "(" + ClosedShoppingRecordList.Count + ")";
                    }
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, ex.Message);
                } finally {
                    //IsBusy = false;
                }
            }
        }

        private List<ShoppingRecordModel> GetAgentShoppingRecordSet(List<SUNCRM_GetAgentShoppingRecordResult> rst) {
            List<ShoppingRecordModel> lst = new List<ShoppingRecordModel>();

            var wMainCatLst = rst.Select
                (x => new {
                    x.wPurchaseDateTime, x.wPurchaseLotNo, x.wWarehouseName,
                    x.wStatus, x.wUpdDt, x.wUpdByName
                }).Distinct().ToList();

            foreach (var item in wMainCatLst) {


                lst.Add(new ShoppingRecordModel {

                    wOrderDateTime = item.wPurchaseDateTime,
                    wWarehouseName = item.wWarehouseName,
                    //wPurchaseOrderNo = item.wPurchaseLotNo,
                    wStatus = item.wStatus,
                    wUpdByName = item.wUpdByName,
                    wUpdDt = item.wUpdDt,
                    wItemName = GetShoppingItemNameList(rst.Where(x => x.wPurchaseLotNo.Equals(item.wPurchaseLotNo)
                                                                && x.wPurchaseDateTime.Equals(item.wPurchaseDateTime)
                                                                && x.wWarehouseName.Equals(item.wWarehouseName)
                                                                && x.wStatus.Equals(item.wStatus)
                                                                && x.wUpdByName.Equals(item.wUpdByName)
                                                                && x.wUpdDt.Equals(item.wUpdDt)
                                                                ).ToList())
                });

            }

            return lst;
        }

        private string GetShoppingItemNameList(List<SUNCRM_GetAgentShoppingRecordResult> rst) {
            string _str = "";

            foreach (var item in rst) {
                _str += (_str != "" ? " | " : "") + item.wItemName + " X " + item.wQty;

            }

            return _str;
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
                    string _crmBarFunctionCd = "CRMBAR_EXPENSES";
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
                case "CRMBAR_EXPENSES":
                    IsShowTab = !IsShowTab;
                    if (IsShowTab) {
                        GetAgentShoppingRecord(wAgentCodeIn);
                    }
                    break;
                case "SHOWACTIVE":
                    IsShowActiveExpenses = !IsShowActiveExpenses;
                    break;
                case "SHOWCLOSED":
                    IsShowClosedExpenses = !IsShowClosedExpenses;
                    break;
            }
        }

        void __UcSubHeaderActiveExpensesVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "IsShowSub":
                    Check_Detail("SHOWACTIVE");
                    break;
            }
        }

        void __UcSubHeaderClosedExpensesVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "IsShowSub":
                    Check_Detail("SHOWCLOSED");
                    break;
            }
        }
        #endregion private functions
    }

    public class ShoppingRecordModel {
        public DateTime wOrderDateTime { get; set; }
        public string wPurchaseOrderNo { get; set; }
        public string wWarehouseName { get; set; }
        public string wItemName { get; set; }
        public int wQty { get; set; }
        public DateTime wUpdDt { get; set; }
        public string wUpdByName { get; set; }
        public string wStatus { get; set; }
        public string wComplaintStatus {
            get {
                return ExpensesRecordStatusLst.Options.Where(x => x.Key.Equals(wStatus)).FirstOrDefault().Title;
            }
        }
        public string wStatusColor {
            get {
                return ExpensesRecordStatusLst.Options.Where(x => x.Key.Equals(wStatus)).FirstOrDefault().wDescr;
            }
        }
    }
}
