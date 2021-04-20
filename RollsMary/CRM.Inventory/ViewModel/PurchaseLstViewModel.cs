using CRM.Inventory.InventoryService;
using CRM.Inventory.Service;
using CRM.Inventory.View;
using CRM.Share.View.Popup;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Helper.Report;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Inventory.ViewModel {
    public class PurchaseLstViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucPagerVM != null) {
                __ucPagerVM.PropertyChanged -= UcPagerVM_PropertyChanged;
                __ucPagerVM.Cleanup();
            }

            if (__searchPanelVM != null) {
                __searchPanelVM.UcList6VM.PropertyChanged -= UcList6VM_PropertyChanged;
                __searchPanelVM.Cleanup();
            }

            base.Cleanup();

            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PurchaseLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region PRIVATE VARIABLES
        private IInventoryRepository __repository;

        private string __lotNoKey = "";
        private string __vendorKey = "";
        private string __categoryKey = "";
        private string __agentCodeKey = "";
        private string __guestCodeKey = "";
        private string __purchaseStatusKey = "";
        private string __pType = "";
        private string __pIsExpired = "";
        private string __statusKey = "";
        private string __departmentKey = "";
        private string __saleStatusKey = "";
        private DateTime? __fromDate;
        private DateTime? __toDate;
        private DateTime? __fromExpiryDt;
        private DateTime? __toExpiryDt;
        private List<MultipleSelection<long>> __warehouseRidXMLKeys;
        #endregion

        #region PROPERTY
        private SearchPanelViewModel __searchPanelVM;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__searchPanelVM == null) {
                    __searchPanelVM = new SearchPanelViewModel(this.FunctionCd) {
                        SearchPanelModel = new List<SearchPanelModel>()
                    };
                    __searchPanelVM.ShowShortSearchPanel();
                }

                return __searchPanelVM;
            }
            private set { Set(() => SearchPanelVM, ref __searchPanelVM, value); }
        }

        private UcPagerViewModel __ucPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel { PageNum = 1 };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }
                return __ucPagerVM;
            }
        }

        private ObservableCollection<GetPurchaseLstResult> __purchaseLst;
        public ObservableCollection<GetPurchaseLstResult> PurchaseLst {
            get { return __purchaseLst; }
            set { Set(() => PurchaseLst, ref __purchaseLst, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private ObservableCollection<Option> __purchasestatusLst;
        public ObservableCollection<Option> PurchaseStatusLst {
            get { return __purchasestatusLst; }
            set { Set(() => PurchaseStatusLst, ref __purchasestatusLst, value); }
        }

        private ObservableCollection<Option> __purchasetypeLst;
        public ObservableCollection<Option> PurchaseTypeLst {
            get { return __purchasetypeLst; }
            set { Set(() => PurchaseTypeLst, ref __purchasetypeLst, value); }
        }

        private ObservableCollection<Option> __vendorLst;
        public ObservableCollection<Option> VendorLst {
            get { return __vendorLst; }
            set { Set(() => VendorLst, ref __vendorLst, value); }
        }

        private ObservableCollection<Option> __warehouseLst;
        public ObservableCollection<Option> WarehouseLst {
            get { return __warehouseLst; }
            set { Set(() => WarehouseLst, ref __warehouseLst, value); }
        }

        private ObservableCollection<Option> __categoryLst;
        public ObservableCollection<Option> CategoryLst {
            get { return __categoryLst; }
            set { Set(() => CategoryLst, ref __categoryLst, value); }
        }

        private ObservableCollection<Option> __warehouseAllLst;
        public ObservableCollection<Option> WarehouseAllLst {
            get { return __warehouseAllLst; }
            set { Set(() => WarehouseAllLst, ref __warehouseAllLst, value); }
        }

        private ObservableCollection<Option> __departmentLst;
        public ObservableCollection<Option> DepartmentLst {
            get { return __departmentLst; }
            set { Set(() => DepartmentLst, ref __departmentLst, value); }
        }

        private ObservableCollection<Option> __expiredLst;
        private ObservableCollection<Option> ExpiredLst {
            get { return __expiredLst; }
            set { Set(() => ExpiredLst, ref __expiredLst, value); }
        }

        private ObservableCollection<Option> __saleStatusLst;
        public ObservableCollection<Option> SaleStatusLst {
            get { return __saleStatusLst; }
            set { Set(() => SaleStatusLst, ref __saleStatusLst, value); }
        }
        #endregion

        #region ICOMMAND
        private ICommand __editPurchaseCommand;
        public ICommand EditPurchaseCommand {
            get { return __editPurchaseCommand ?? (__editPurchaseCommand = new RelayCommand<GetPurchaseLstResult>(EditPurchase)); }
        }

        private ICommand __deletePurchaseCommand;
        public ICommand DeletePurchaseCommand {
            get { return __deletePurchaseCommand ?? (__deletePurchaseCommand = new RelayCommand<GetPurchaseLstResult>(DeletePurchase)); }
        }

        private ICommand __sendSMSCommand;
        public ICommand SendSMSCommand {
            get { return __sendSMSCommand ?? (__sendSMSCommand = new RelayCommand<GetPurchaseLstResult>(SendSMS)); }
        }
        #endregion

        #region CONSTRUCTOR
        public PurchaseLstViewModel(IInventoryRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.PURCHASELST;
            ModuleTitle = "PURCHASELST";
            TitleName = Lang.txtPurchaseLst;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SaveCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.SearchStr = null;

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            await this.LoadSearchPanelData();
            this.SearchPanelVM.ShowShortSearchPanel();
            this.SearchPanelVM.UcList5VM.SelectedValue = "A";
            this.SearchPanelVM.UcList6VM.PropertyChanged -= UcList6VM_PropertyChanged;
            this.SearchPanelVM.UcList6VM.PropertyChanged += UcList6VM_PropertyChanged;
            this.SearchPanelVM.UcList6VM.SelectedValue = LoginInfo.wDept;

            this.IsBusy = false;

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.PURCHASELST };
            CreatePopup(typeof(PurchaseDtlView), string.Empty, _param, true, ActionType.INSERT);

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_ResetCommand() {
            SearchPanelVM.Reset();
            this.SearchPanelVM.UcList5VM.SelectedValue = "A";
            this.SearchPanelVM.UcList6VM.SelectedValue = LoginInfo.wDept;

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_SearchCommand() {
            SearchStr = SearchPanelVM.GetSearchStr();
            GetFilterResult(false);

            UcPagerVM.PageNum = 1;
        }

        public async override void Real_Run_ListViewExportAllCommand(object pListView) {
            try {
                this.IsBusy = true;

                var _rp = await Task.Run(() => this.LoadData(1, int.MaxValue));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0)
                    ExportToExcel.ExportFromListView<GetPurchaseLstResult>(pListView as ListView, list);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        public async override void Run_ExportCommand() {
            try {
                this.IsBusy = true;

                this.GetFilterResult(false);

                var _filterLst = new Dictionary<string, string>() {
                    { "pLotNo", __lotNoKey },
                    { "pVendorRid",  __vendorKey},
                    { "pCategoryRid",  __categoryKey},
                    { "pAgentCodeIn",  __agentCodeKey},
                    { "pGuestCodeIn", __guestCodeKey},
                    { "pFromDt", __fromDate?.ToString("yyyy-MM-dd") },
                    { "pToDt", __toDate?.ToString("yyyy-MM-dd")},
                    { "pFromExpiryDt",  __fromExpiryDt?.ToString("yyyy-MM-dd")},
                    { "pToExpiryDt",  __toExpiryDt?.ToString("yyyy-MM-dd")},
                    { "pType", __pType },
                    { "pIsExpired", __pIsExpired},
                    { "pPurchaseStatus", __purchaseStatusKey},
                    { "pDepartmentCode", __departmentKey},
                    { "pWarehouseRid", __warehouseRidXMLKeys?.Count > 0 ? string.Join(",", __warehouseRidXMLKeys.Select(item => item.SelectionItem)) : null},
                    { "pStatus", __statusKey },
                    { "pSaleStatus", __saleStatusKey}
                };

                var _rt = new GetPurchaseReportRt() {
                    pXMLFilter = $"<Filter {string.Join(" ", _filterLst.Where(x => !string.IsNullOrWhiteSpace(x.Value)).Select(x => $"{x.Key}=\"{x.Value}\""))}/>",
                    pLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = await Task.Run(() => __repository.GetPurchaseReport(_rt));
                if (_rp?.msg == "OK") {
                    if (_rp.wData?.Length > 0) {
                        Open_Files(_rp.wData, this.FunctionCd, ExportFileType.EXCEL, 0);
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    if (_rp != null)
                        ShowMessage(DialogType.Error, _rp.msg);
                }
            } catch (Exception e) {
                this.ShowMessage(DialogType.Error, e.Message);
            } finally {
                this.IsBusy = false;
            }
        }

        public async override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pActionType) {
                case "DELETE":
                    OnDeletePurchase(pParam.bData as GetPurchaseLstResult);

                    this.IsBusy = true;
                    await LoadData();
                    this.IsBusy = false;

                    break;
            }
        }
        #endregion

        #region PROPERTY CHANGE EVENTS
        private async void UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    // 翻頁時，如果搜索條件有改變，必須要輸入行動碼才能Load數據
                    if (SearchStr != SearchPanelVM.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        this.IsBusy = true;
                        await this.LoadData();
                        this.IsBusy = false;
                    }
                    break;
            }
        }
        private void UcList6VM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                this.IsBusy = true;

                WarehouseLst = this.LoadWarehouse((sender as UcListViewModel).SelectedValue);

                SearchPanelVM.UcList7VM.ItemList = WarehouseLst.OrderBy(item => item.Title).ToList();
                SearchPanelVM.RefreshLayout();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                this.IsBusy = false;
            }
        }
        #endregion

        #region ASYNC CALLS
        private async Task LoadSearchPanelData() {
            try {
                ObservableCollection<Option> _statusLst = null;
                ObservableCollection<Option> _vendorLst = null;
                ObservableCollection<Option> _departmentLst = null;
                ObservableCollection<Option> _categoryLst = null;
                ObservableCollection<Option> _purchaseStatusLst = null;
                ObservableCollection<Option> _purchaseTypeLst = null;
                ObservableCollection<Option> _warehouseAllLst = null;
                ObservableCollection<Option> _expiredLst = null;
                ObservableCollection<Option> _saleStatusLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => Thread.Sleep(500), // 此處要加個延時，否則線程切換會導致界面卡比較長時間
                        () => _statusLst = this.LoadStatus(),
                        () => _vendorLst = this.LoadVendor(),
                        () => _departmentLst = this.LoadDepartment(),
                        () => _warehouseAllLst = this.LoadWarehouse(),
                        () => _categoryLst = this.LoadCategory(),
                        () => _purchaseStatusLst = this.LoadPurchaseStatus(),
                        () => _purchaseTypeLst = this.LoadPurchaseType(),
                        () => _saleStatusLst = this.LoadSaleStatus(),
                        () => _expiredLst = new ObservableCollection<Option> { new Option { Title = Lang.global_txtYes, Key = "" } });
                });

                StatusLst = _statusLst;
                VendorLst = _vendorLst;
                DepartmentLst = _departmentLst;
                CategoryLst = _categoryLst;
                PurchaseStatusLst = _purchaseStatusLst;
                PurchaseTypeLst = _purchaseTypeLst;
                WarehouseAllLst = _warehouseAllLst;
                ExpiredLst = _expiredLst;
                SaleStatusLst = _saleStatusLst;

                this.SearchPanelVM = this.GetSearchPanelVM();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> LoadStatus() {
            var _lst = new ObservableCollection<Option> { new Option { Title = Lang.txtAll, Key = "" } };

            _lst.AddRange(SysInfo.mCRMDBLookup?.Where(item => item.wType == "COMMON_STATUS").Select(item => new Option { Title = item.wTitle, Key = item.wCode }));

            return _lst;
        }

        private ObservableCollection<Option> LoadPurchaseStatus() {
            var _lst = new ObservableCollection<Option> { new Option { Title = Lang.txtAll, Key = "" } };

            var _rt = new GetProcessLstRt() {
                pScopeType = "STATE",
                pProcessType = "INVENTORY_PURCHASE",
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = __repository.GetProcessLst(_rt);
            _lst.AddRange(_rp?.wLst?.GroupBy(item => item.wCurrectStepValue).Select(item => new Option { Title = SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType.Equals("INVENTORY_PURCHASE") && x.wCode == item.Key)?.wTitle, Key = item.Key }));

            return _lst;
        }

        private ObservableCollection<Option> LoadPurchaseType() {
            var _lst = new ObservableCollection<Option> { new Option { Title = Lang.txtAll, Key = "" } };

            _lst.AddRange(SysInfo.mCRMDBLookup.Where(item => item.wType == "PURCHASE_TYPE" && item.wStatus == 'A').Select(item => new Option { Title = item.wTitle, Key = item.wCode }));

            return _lst;
        }

        private ObservableCollection<Option> LoadVendor() {
            var _lst = new ObservableCollection<Option> { new Option { Title = Lang.txtAll, Key = "" } };

            var _rp = __repository.GetVendorLst(new GetVendorLstRt() {
                pName = "",
                pTel = "",
                pStatus = ' ',
                pPageNum = 1,
                pPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            });
            _lst.AddRange(_rp?.wLst?.Select(item => new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? item.wCName : item.wEName), Key = item.RowID.ToString() }));

            return _lst;
        }

        private ObservableCollection<Option> LoadWarehouse(string pDeptCd = "") {
            var _lst = new ObservableCollection<Option>();
            if (pDeptCd == "")
                _lst.Add(new Option { Title = Lang.All, Key = "" });

            var _rt = new GetWarehouseLstRt() {
                pRowID = 0,
                pName = "",
                pDepartmentCode = pDeptCd,
                pCounterRid = 0,
                pIsDefault = ' ',
                pWarehouseRidXML = null,
                pStatus = ' ',
                pPageNum = 1,
                pPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = __repository.GetWarehouseLst(_rt);
            _lst.AddRange(_rp?.wLst?.Select(item => new Option { Title = LoginInfo.wUsrSysLang.ToLower() == "en-gb" ? item.wEName : item.wCName, Key = item.RowID.ToString() }));

            return _lst;
        }

        private ObservableCollection<Option> LoadDepartment() {
            ObservableCollection<Option> _departmentLst = new ObservableCollection<Option>();
            _departmentLst.Add(new Option { Title = Lang.txtAll, Key = "" });

            _departmentLst.AddRange(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept);

            return _departmentLst;
        }

        private ObservableCollection<Option> LoadCategory() {
            var _lst = new ObservableCollection<Option> { new Option { Title = Lang.txtAll, Key = "" } };

            var _rt = new GetItemCategoryLstRt() {
                pName = "",
                pStatus = ' ',
                pPageNum = 1,
                pPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = __repository.GetItemCategoryLst(_rt);
            _lst.AddRange(_rp?.wLst?.Select(item => new Option { Title = (LoginInfo.wUsrSysLang == "zh-TW" ? item.wCName : item.wEName), Key = item.RowID.ToString() }));

            return _lst;
        }

        private ObservableCollection<Option> LoadSaleStatus() {
            var _lst = new ObservableCollection<Option> {
                new Option { Title = Lang.txtAll, Key = string.Empty },
                new Option { Key = "OPEN" },
                new Option { Key = "COMPLETE" }
            };

            _lst.Where(item => !string.IsNullOrWhiteSpace(item.Key)).Foreach(item => item.Title = SysInfo.mCRMDBLookup.FirstOrDefault(x => x.wType == "INVENTORY_SALES" && x.wStatus == 'A' && x.wCode == item.Key)?.wTitle);

            return _lst;
        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Run(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    PurchaseLst = new ObservableCollection<GetPurchaseLstResult>(list);
                    PurchaseLst.Foreach(item => item.wIsAllowDel = ((item.wStatus != 'A' || item.wPurchaseStatus == "COMPLETE" || !WarehouseLst.Where(x => x.Key == item.wInWarehouseRid.ToString()).Any()) ? false : true));

                    UcPagerVM.RecordCount = list.First().wRecordCount ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    PurchaseLst?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetPurchaseLstRp LoadData(int pageNum, int pageSize) {
            var _rt = new GetPurchaseLstRt() {
                pLotNo = string.IsNullOrEmpty(__lotNoKey) ? "" : __lotNoKey,
                pVendorRid = string.IsNullOrEmpty(__vendorKey) ? 0 : Convert.ToInt64(__vendorKey),
                pCategoryRid = string.IsNullOrEmpty(__categoryKey) ? 0 : Convert.ToInt64(__categoryKey),
                pAgentCodeIn = __agentCodeKey,
                pGuestCodeIn = __guestCodeKey,
                pFromDt = __fromDate,
                pToDt = __toDate,
                pFromExpiryDt = __fromExpiryDt,
                pToExpiryDt = __toExpiryDt,
                pType = string.IsNullOrEmpty(__pType) ? "" : __pType,
                pIsExpired = __pIsExpired,
                pPurchaseStatus = string.IsNullOrEmpty(__purchaseStatusKey) ? "" : __purchaseStatusKey,
                pDepartmentCode = string.IsNullOrEmpty(__departmentKey) ? "" : __departmentKey,
                pWarehouseRidXML = __warehouseRidXMLKeys == null ? null : __warehouseRidXMLKeys.ToArray(),
                pLang = LoginInfo.wUsrSysLang,
                pStatus = string.IsNullOrEmpty(__statusKey) ? ' ' : Convert.ToChar(__statusKey),
                pSaleStatus = __saleStatusKey.IsNull(string.Empty),
                pPageNum = pageNum,
                pPageSize = pageSize,
                bIp = LoginInfo.wCurrentIp
            };
            return __repository.GetPurchaseLst(_rt);
        }


        private GetPurchaseLstResult[] LoadDataCallback(GetPurchaseLstRp _rp) {
            if (_rp.msg == "OK") {
                if ((_rp?.wLst?.Length ?? 0) > 0) {
                    foreach (var item in _rp.wLst) {
                        item.wLotNoDisplay = item.wLotNo.Substring(item.wLotNo.IndexOf('-') + 1, item.wLotNo.Length - item.wLotNo.IndexOf('-') - 1);
                        item.wVendorName = VendorLst.FirstOrDefault(x => x.Key == Convert.ToString(item.wVendorRid))?.Title ?? "";
                        item.wInWarehouseName = WarehouseAllLst.FirstOrDefault(x => x.Key == Convert.ToString(item.wInWarehouseRid))?.Title ?? "";
                        item.wPurchaseTypeName = PurchaseTypeLst.FirstOrDefault(x => x.Key == item.wType)?.Title ?? "";
                        item.wPurchaseStatusName = PurchaseStatusLst.FirstOrDefault(v => v.Key == item.wPurchaseStatus)?.Title ?? "";
                        item.wMaturityDate = string.IsNullOrEmpty(item.wAgentCodeIn) ? null : ((item.wMaturityDate?.Date == null || item.wMaturityDate?.Date.ToString("yyyy-MM-dd") == "0001-01-01") && item.wPurchaseStatus == "COMPLETE") ? DateTime.Now.AddDays(90) : item.wMaturityDate;
                        item.wStockStatus = item.wMaturityDate?.Date == null ? null : DateTime.Now.Date.CompareTo(item.wMaturityDate?.Date) < 0 ? Lang.global_txtNotExpired : Lang.global_txtExpired;

                        // 落單服務櫃台
                        var _serviceCounter = SysInfo.mServiceCounter?.FirstOrDefault(x => x.RowID == item.wPurchaseCounter.TryParse<long>());
                        if (_serviceCounter != null)
                            item.wPurchaseCounter = $"{_serviceCounter.wCode} - {_serviceCounter.wName}";
                    }

                    return _rp.wLst;
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
            return null;
        }
        #endregion

        #region PRIVATE FUNCTIONS
        private async void EditPurchase(GetPurchaseLstResult result) {
            ModelBase _param = new ModelBase() {
                bRowID = result.RowID,
                bData = result,
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.PURCHASELST
            };
            CreatePopup(typeof(PurchaseDtlView), string.Empty, _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await LoadData();
            this.IsBusy = false;
        }

        private void DeletePurchase(GetPurchaseLstResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result });
            }
        }

        private async void OnDeletePurchase(GetPurchaseLstResult result) {
            if (result?.RowID > 0) {
                try {
                    // Check經手人，如果沒有，提示經手人錯誤
                    long _wUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
                    if (_wUpdBy <= 0) {
                        throw new ArgumentException(Lang.global_msgMissActionCode);
                    } else {
                        IsBusy = true;

                        result.wUpdBy = _wUpdBy;
                        result.RecordState = "D";

                        var _rt = new SetPurchaseRt {
                            pLst = new[] { Utils.CastWithPropertyNames<GetPurchaseResult>(result) },
                            bMainCompNo = LoginInfo.wCompMainNo,
                            bIp = LoginInfo.wCurrentIp
                        };

                        var _rp = await Task.Run(() => __repository.SetPurchase(_rt));

                        if (_rp.msg != "OK") {
                            ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Purchase - Delete", ParamIn.bActionType.ToString(), _rp.msg));
                        } else {
                            await LoadData();

                            ShowMessage(DialogType.Information, Lang.Msg_DelSuccess);
                        }
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Purchase - Delete", e.Message));
                } finally {
                    IsBusy = false;
                }
            }
        }

        private void SendSMS(GetPurchaseLstResult result) {
            CreatePopup(typeof(PopupCRMSMSPreviewView), string.Empty, new ModelBase() {
                bPageActionType = SMSTemplateType.SMS_CRM_PURCHASE_REMINDER,
                bRowID = result.RowID,
                bRefNo = "SMS_CRM_PURCHASE_REMINDER",
                bMsg = result.wNotifier,
                bAgentCodeIn = result.wAgentCodeIn
            }, true);
        }

        private void GetFilterResult(bool pIsInit) {
            __lotNoKey = "";
            __vendorKey = "";
            __categoryKey = "";
            __agentCodeKey = "";
            __guestCodeKey = "";
            __fromDate = null;
            __toDate = null;
            __fromExpiryDt = null;
            __toExpiryDt = null;
            __purchaseStatusKey = "";
            __pType = "";
            __pIsExpired = "";
            //__spvm.UcList5VM.SelectedValue = "A";
            __statusKey = "A";
            __departmentKey = "";
            __saleStatusKey = "";
            __warehouseRidXMLKeys = new List<MultipleSelection<long>>();

            if (!pIsInit) {
                __lotNoKey = SearchPanelVM.wText1;
                __vendorKey = SearchPanelVM.UcList1VM.Key;
                __categoryKey = SearchPanelVM.UcList3VM.Key;
                __agentCodeKey = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn.IsNull(string.Empty);
                __guestCodeKey = SearchPanelVM.UcAgentCodeVM2.wAgentCodeIn.IsNull(string.Empty);
                __fromDate = SearchPanelVM.UcDateTimePeriodVM?.wFmDate;
                __toDate = SearchPanelVM.UcDateTimePeriodVM?.wToDate;
                __fromExpiryDt = SearchPanelVM.UcDateTimePeriod2VM?.wFmDate;
                __toExpiryDt = SearchPanelVM.UcDateTimePeriod2VM?.wToDate;
                __purchaseStatusKey = SearchPanelVM.UcList4VM.Key;
                __pType = SearchPanelVM.UcList10VM.Key;
                __statusKey = SearchPanelVM.UcList5VM?.Key ?? __statusKey;
                __departmentKey = SearchPanelVM.UcList6VM.Key;
                __saleStatusKey = SearchPanelVM.UcList2VM.Key;
                SearchPanelVM.UcList7VM.ItemList.Where(item => item.IsSelected && !string.IsNullOrWhiteSpace(item.Key)).Foreach(item => { __warehouseRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(item.Key) }); });
                __pIsExpired = SearchPanelVM.UcList9VM.ItemList.Any(item => item.IsSelected) ? "Y" : "N";
            }
        }

        private SearchPanelViewModel GetSearchPanelVM() {
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
                SearchPanelModel = new List<SearchPanelModel>()
            };

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.Text1,
                    pSeq = 1,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.wLotNo
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.UcList1,
                    pUcList_ItemListName = Lang.wVendorName,
                    pVisibility = true,
                    pSeq = 2,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = VendorLst?.ToList() ?? new List<Option>(),
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.UcList6,
                    pUcList_ItemListName = Lang.wDepartment,
                    pVisibility = true,
                    pSeq = 3,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = DepartmentLst?.ToList() ?? new List<Option>(),
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
               new SearchPanelModel {
                   pName = "pWarehouseRidXML",
                   pControl = SearchControl.UcList7,
                   pSeq = 4,
                   pVisibility = true,
                   pParentPanel = ParentPanel.NormalPanel,
                   pUcList_ItemList = WarehouseLst?.ToList() ?? new List<Option>(),
                   pUcList_ItemListName = Lang.txtWarehouse,
                   pUcList_SelectionMode = SelectionMode.Multiple,
                   pUcList_ShowType = UcListShowType.ListBox
               });

            _spvm.SearchPanelModel.Add(
               new SearchPanelModel {
                   pName = "pAgentCodeIn",
                   pControl = SearchControl.AgentCode,
                   _pAgentCode_Text = Lang.txtOrderAccount,
                   pSeq = 5,
                   pVisibility = true,
               });

            _spvm.SearchPanelModel.Add(
              new SearchPanelModel {
                  pName = "pGuestCodeIn",
                  pControl = SearchControl.AgentCode2,
                  _pAgentCode_Text = Lang.txtGuestAccount,
                  pSeq = 6,
                  pVisibility = true,
              });

            _spvm.SearchPanelModel.Add(
              new SearchPanelModel {
                  pControl = SearchControl.UcList3,
                  pUcList_ItemListName = Lang.txtItemCategory,
                  pVisibility = true,
                  pSeq = 7,
                  pParentPanel = ParentPanel.NormalPanel,
                  pUcList_ItemList = CategoryLst?.ToList() ?? new List<Option>(),
                  pUcList_SelectionMode = SelectionMode.Single,
                  pUcList_ShowType = UcListShowType.ComboBox
              });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.DateTimePeriod,
                    pSeq = 8,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDatePeriod_txtDatePeriod = Lang.wTime,
                    pDatePeriod_IsShowDateShift = false,
                    pDatePeriod_IsShowTime = false
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.DateTimePeriod2,
                    pSeq = 9,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDatePeriod_txtDatePeriod = Lang.wExpiryDate,
                    pDatePeriod_IsShowDateShift = false,
                    pDatePeriod_IsShowTime = false
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.UcList9,
                    pUcList_ItemListName = Lang.global_txtExpired,
                    pVisibility = true,
                    pSeq = 10,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = ExpiredLst?.ToList() ?? new List<Option>(),
                    pUcList_SelectionMode = SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.ListBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.UcList10,
                    pUcList_ItemListName = Lang.txtType,
                    pVisibility = true,
                    pSeq = 11,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = PurchaseTypeLst?.ToList() ?? new List<Option>(),
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                 new SearchPanelModel {
                     pControl = SearchControl.UcList4,
                     pUcList_ItemListName = Lang.wPurchaseStatus,
                     pVisibility = true,
                     pSeq = 12,
                     pParentPanel = ParentPanel.NormalPanel,
                     pUcList_ItemList = PurchaseStatusLst?.ToList() ?? new List<Option>(),
                     pUcList_SelectionMode = SelectionMode.Single,
                     pUcList_ShowType = UcListShowType.ComboBox
                 });

            _spvm.SearchPanelModel.Add(
                 new SearchPanelModel {
                     pControl = SearchControl.UcList2,
                     pUcList_ItemListName = Lang.wSalesStatus,
                     pVisibility = true,
                     pSeq = 13,
                     pParentPanel = ParentPanel.NormalPanel,
                     pUcList_ItemList = SaleStatusLst.ToList(),
                     pUcList_SelectionMode = SelectionMode.Single,
                     pUcList_ShowType = UcListShowType.ComboBox
                 });

            _spvm.SearchPanelModel.Add(
                 new SearchPanelModel {
                     pControl = SearchControl.UcList5,
                     pUcList_ItemListName = Lang.wStatus,
                     pVisibility = true,
                     pSeq = 14,
                     pParentPanel = ParentPanel.NormalPanel,
                     pUcList_ItemList = StatusLst?.ToList() ?? new List<Option>(),
                     pUcList_SelectionMode = SelectionMode.Single,
                     pUcList_ShowType = UcListShowType.ComboBox
                 });

            _spvm.UcAgentCodeVM.IsPopup = false;
            _spvm.UcAgentCodeVM.IsShowAgentRemark = false;
            _spvm.UcAgentCodeVM2.IsPopup = false;
            _spvm.UcAgentCodeVM2.IsShowAgentRemark = false;

            return _spvm;
        }
        #endregion
    }
}
