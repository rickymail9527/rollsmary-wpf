using CRM.Inventory.Service;
using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Ioc;
using Microsoft.Practices.ServiceLocation;
using RollsMary.Share.Global;

namespace CRM.Inventory.ViewModel {
    /// <summary>
    /// This class contains static references to all the view models in the
    /// application and provides an entry point for the bindings.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public class ViewModelLocator {
        static ViewModelLocator() {
            ServiceLocator.SetLocatorProvider(() => SimpleIoc.Default);

            if (ViewModelBase.IsInDesignModeStatic) {
                SimpleIoc.Default.Register<IInventoryRepository, InventoryRepository>();
                SimpleIoc.Default.Register<VendorLstViewModel>();
                SimpleIoc.Default.Register<VendorDtlViewModel>();
                SimpleIoc.Default.Register<WarehouseLstViewModel>();
                SimpleIoc.Default.Register<WarehouseDtlViewModel>();
                SimpleIoc.Default.Register<ItemLstViewModel>();
                SimpleIoc.Default.Register<ItemDtlViewModel>();
                SimpleIoc.Default.Register<ItemSerialDtlViewModel>();
                SimpleIoc.Default.Register<ItemCategoryLstViewModel>();
                SimpleIoc.Default.Register<ItemCategoryDtlViewModel>();
                SimpleIoc.Default.Register<PurchaseLstViewModel>();
                SimpleIoc.Default.Register<PurchaseDtlViewModel>();
                SimpleIoc.Default.Register<PurchaseItemDtlViewModel>();
                SimpleIoc.Default.Register<PurchaseConfirmQtyDtlViewModel>();
                SimpleIoc.Default.Register<PurchaseItemSerialDtlViewModel>();
                SimpleIoc.Default.Register<PurchaseItemSerialLstViewModel>();
                SimpleIoc.Default.Register<StockAdjustmentLstViewModel>();
                SimpleIoc.Default.Register<StockAdjustmentDtlViewModel>();
                SimpleIoc.Default.Register<StockAdjustmentItemDtlViewModel>();
                SimpleIoc.Default.Register<StockAdjustmentLotNoDtlViewModel>();
                SimpleIoc.Default.Register<StockSalesLstViewModel>();
                SimpleIoc.Default.Register<StockSalesDtlViewModel>();
                //SimpleIoc.Default.Register<StockSalesItemDtlViewModel>();
                //SimpleIoc.Default.Register<StockSalesLotNoDtlViewModel>();
                SimpleIoc.Default.Register<StockMovementLstViewModel>();
                SimpleIoc.Default.Register<StockMovementDtlViewModel>();
                SimpleIoc.Default.Register<StockMovementItemDtlViewModel>();
                SimpleIoc.Default.Register<StockMovementLotNoDtlViewModel>();
                SimpleIoc.Default.Register<StockInventoryLstViewModel>();
                SimpleIoc.Default.Register<StockInventoryDetailLstViewModel>();
            } else {
                SimpleIoc.Default.Register<IInventoryRepository, InventoryRepository>();
                SimpleIoc.Default.Register<VendorLstViewModel>();
                SimpleIoc.Default.Register<VendorDtlViewModel>();
                SimpleIoc.Default.Register<WarehouseLstViewModel>();
                SimpleIoc.Default.Register<WarehouseDtlViewModel>();
                SimpleIoc.Default.Register<ItemLstViewModel>();
                SimpleIoc.Default.Register<ItemDtlViewModel>();
                SimpleIoc.Default.Register<ItemSerialDtlViewModel>();
                SimpleIoc.Default.Register<ItemCategoryLstViewModel>();
                SimpleIoc.Default.Register<ItemCategoryDtlViewModel>();
                SimpleIoc.Default.Register<PurchaseLstViewModel>();
                SimpleIoc.Default.Register<PurchaseDtlViewModel>();
                SimpleIoc.Default.Register<PurchaseItemDtlViewModel>();
                SimpleIoc.Default.Register<PurchaseConfirmQtyDtlViewModel>();
                SimpleIoc.Default.Register<PurchaseItemSerialDtlViewModel>();
                SimpleIoc.Default.Register<PurchaseItemSerialLstViewModel>();
                SimpleIoc.Default.Register<StockAdjustmentLstViewModel>();
                SimpleIoc.Default.Register<StockAdjustmentDtlViewModel>();
                SimpleIoc.Default.Register<StockAdjustmentItemDtlViewModel>();
                SimpleIoc.Default.Register<StockAdjustmentLotNoDtlViewModel>();
                SimpleIoc.Default.Register<StockSalesLstViewModel>();
                SimpleIoc.Default.Register<StockSalesDtlViewModel>();
                //SimpleIoc.Default.Register<StockSalesItemDtlViewModel>();
                //SimpleIoc.Default.Register<StockSalesLotNoDtlViewModel>();
                SimpleIoc.Default.Register<StockMovementLstViewModel>();
                SimpleIoc.Default.Register<StockMovementDtlViewModel>();
                SimpleIoc.Default.Register<StockMovementItemDtlViewModel>();
                SimpleIoc.Default.Register<StockMovementLotNoDtlViewModel>();
                SimpleIoc.Default.Register<StockInventoryLstViewModel>();
                SimpleIoc.Default.Register<StockInventoryDetailLstViewModel>();
            }

        }

        #region Vendor Master
        internal static VendorLstViewModel VendorLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<VendorLstViewModel>(pKey);
            VendorLstViewModel _vm = ServiceLocator.Current.GetInstance<VendorLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static VendorDtlViewModel VendorDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<VendorDtlViewModel>(pKey);
            VendorDtlViewModel _vm = ServiceLocator.Current.GetInstance<VendorDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        #region Item Master
        internal static ItemLstViewModel ItemLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<ItemLstViewModel>(pKey);
            ItemLstViewModel _vm = ServiceLocator.Current.GetInstance<ItemLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static ItemDtlViewModel ItemDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<ItemDtlViewModel>(pKey);
            ItemDtlViewModel _vm = ServiceLocator.Current.GetInstance<ItemDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static ItemSerialDtlViewModel ItemSerialDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<ItemDtlViewModel>(pKey);
            ItemSerialDtlViewModel _vm = ServiceLocator.Current.GetInstance<ItemSerialDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        #region Warehouse Master
        internal static WarehouseLstViewModel WarehouseLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<WarehouseLstViewModel>(pKey);
            WarehouseLstViewModel _vm = ServiceLocator.Current.GetInstance<WarehouseLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static WarehouseDtlViewModel WarehouseDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<WarehouseDtlViewModel>(pKey);
            WarehouseDtlViewModel _vm = ServiceLocator.Current.GetInstance<WarehouseDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        #region Item Category Master
        internal static ItemCategoryLstViewModel ItemCategoryLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<ItemCategoryLstViewModel>(pKey);
            ItemCategoryLstViewModel _vm = ServiceLocator.Current.GetInstance<ItemCategoryLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static ItemCategoryDtlViewModel ItemCategoryDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<ItemCategoryDtlViewModel>(pKey);
            ItemCategoryDtlViewModel _vm = ServiceLocator.Current.GetInstance<ItemCategoryDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        #region Purchase Entry
        internal static PurchaseLstViewModel PurchaseLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<PurchaseLstViewModel>(pKey);
            PurchaseLstViewModel _vm = ServiceLocator.Current.GetInstance<PurchaseLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static PurchaseDtlViewModel PurchaseDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<PurchaseDtlViewModel>(pKey);
            PurchaseDtlViewModel _vm = ServiceLocator.Current.GetInstance<PurchaseDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static PurchaseItemDtlViewModel PurchaseItemDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<PurchaseItemDtlViewModel>(pKey);
            PurchaseItemDtlViewModel _vm = ServiceLocator.Current.GetInstance<PurchaseItemDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static PurchaseConfirmQtyDtlViewModel PurchaseConfirmQtyDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<PurchaseConfirmQtyDtlViewModel>(pKey);
            PurchaseConfirmQtyDtlViewModel _vm = ServiceLocator.Current.GetInstance<PurchaseConfirmQtyDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static PurchaseItemSerialDtlViewModel PurchaseItemSerialDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<PurchaseItemSerialDtlViewModel>(pKey);
            PurchaseItemSerialDtlViewModel _vm = ServiceLocator.Current.GetInstance<PurchaseItemSerialDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static PurchaseItemSerialLstViewModel PurchaseItemSerialLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<PurchaseItemSerialLstViewModel>(pKey);
            PurchaseItemSerialLstViewModel _vm = ServiceLocator.Current.GetInstance<PurchaseItemSerialLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        #endregion

        #region Stock Sales
        internal static StockSalesLstViewModel StockSalesLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<StockSalesLstViewModel>(pKey);
            StockSalesLstViewModel _vm = ServiceLocator.Current.GetInstance<StockSalesLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static StockSalesDtlViewModel StockSalesDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<StockSalesDtlViewModel>(pKey);
            StockSalesDtlViewModel _vm = ServiceLocator.Current.GetInstance<StockSalesDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        //internal static StockSalesItemDtlViewModel StockSalesItemDtlViewMain(string pKey) {
        //    string _key = Func.Get_RealKey<StockSalesItemDtlViewModel>(pKey);
        //    StockSalesItemDtlViewModel _vm = ServiceLocator.Current.GetInstance<StockSalesItemDtlViewModel>(_key);
        //    _vm.TypeKey = _key;
        //    return _vm;
        //}
        //internal static StockSalesLotNoDtlViewModel StockSalesLotNoDtlViewMain(string pKey) {
        //    string _key = Func.Get_RealKey<StockSalesLotNoDtlViewModel>(pKey);
        //    StockSalesLotNoDtlViewModel _vm = ServiceLocator.Current.GetInstance<StockSalesLotNoDtlViewModel>(_key);
        //    _vm.TypeKey = _key;
        //    return _vm;
        //}
        #endregion

        #region StockAdjustment
        internal static StockAdjustmentLstViewModel StockAdjustmentLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<StockAdjustmentLstViewModel>(pKey);
            StockAdjustmentLstViewModel _vm = ServiceLocator.Current.GetInstance<StockAdjustmentLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static StockAdjustmentDtlViewModel StockAdjustmentDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<StockAdjustmentDtlViewModel>(pKey);
            StockAdjustmentDtlViewModel _vm = ServiceLocator.Current.GetInstance<StockAdjustmentDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static StockAdjustmentItemDtlViewModel StockAdjustmentItemDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<StockAdjustmentItemDtlViewModel>(pKey);
            StockAdjustmentItemDtlViewModel _vm = ServiceLocator.Current.GetInstance<StockAdjustmentItemDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static StockAdjustmentLotNoDtlViewModel StockAdjustmentLotNoDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<StockAdjustmentLotNoDtlViewModel>(pKey);
            StockAdjustmentLotNoDtlViewModel _vm = ServiceLocator.Current.GetInstance<StockAdjustmentLotNoDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        #region Stock Movement
        internal static StockMovementLstViewModel StockMovementLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<StockMovementLstViewModel>(pKey);
            StockMovementLstViewModel _vm = ServiceLocator.Current.GetInstance<StockMovementLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static StockMovementDtlViewModel StockMovementDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<StockMovementDtlViewModel>(pKey);
            StockMovementDtlViewModel _vm = ServiceLocator.Current.GetInstance<StockMovementDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static StockMovementItemDtlViewModel StockMovementItemDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<StockMovementItemDtlViewModel>(pKey);
            StockMovementItemDtlViewModel _vm = ServiceLocator.Current.GetInstance<StockMovementItemDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        internal static StockMovementLotNoDtlViewModel StockMovementLotNoDtlViewMain(string pKey) {
            string _key = Func.Get_RealKey<StockMovementLotNoDtlViewModel>(pKey);
            StockMovementLotNoDtlViewModel _vm = ServiceLocator.Current.GetInstance<StockMovementLotNoDtlViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }
        #endregion

        #region Stock Inventory Query
        internal static StockInventoryLstViewModel StockInventoryLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<StockInventoryLstViewModel>(pKey);
            StockInventoryLstViewModel _vm = ServiceLocator.Current.GetInstance<StockInventoryLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        internal static StockInventoryDetailLstViewModel StockInventoryDetailLstViewMain(string pKey) {
            string _key = Func.Get_RealKey<StockInventoryDetailLstViewModel>(pKey);
            StockInventoryDetailLstViewModel _vm = ServiceLocator.Current.GetInstance<StockInventoryDetailLstViewModel>(_key);
            _vm.TypeKey = _key;
            return _vm;
        }

        #endregion

        /// <summary>
        /// Cleans up all the resources.
        /// </summary>
        public static void Cleanup() {
            SimpleIoc.Default.Unregister<IInventoryRepository>();
            SimpleIoc.Default.Unregister<VendorLstViewModel>();
            SimpleIoc.Default.Unregister<VendorDtlViewModel>();
            SimpleIoc.Default.Unregister<WarehouseLstViewModel>();
            SimpleIoc.Default.Unregister<WarehouseDtlViewModel>();
            SimpleIoc.Default.Unregister<ItemLstViewModel>();
            SimpleIoc.Default.Unregister<ItemDtlViewModel>();
            SimpleIoc.Default.Unregister<ItemSerialDtlViewModel>();
            SimpleIoc.Default.Unregister<ItemCategoryLstViewModel>();
            SimpleIoc.Default.Unregister<ItemCategoryDtlViewModel>();
            SimpleIoc.Default.Unregister<PurchaseLstViewModel>();
            SimpleIoc.Default.Unregister<PurchaseDtlViewModel>();
            SimpleIoc.Default.Unregister<PurchaseItemDtlViewModel>();
            SimpleIoc.Default.Unregister<PurchaseConfirmQtyDtlViewModel>();
            SimpleIoc.Default.Unregister<PurchaseItemSerialDtlViewModel>();
            SimpleIoc.Default.Unregister<PurchaseItemSerialLstViewModel>();
            SimpleIoc.Default.Unregister<StockAdjustmentLstViewModel>();
            SimpleIoc.Default.Unregister<StockAdjustmentDtlViewModel>();
            SimpleIoc.Default.Unregister<StockAdjustmentItemDtlViewModel>();
            SimpleIoc.Default.Unregister<StockAdjustmentLotNoDtlViewModel>();
            SimpleIoc.Default.Unregister<StockSalesLstViewModel>();
            SimpleIoc.Default.Unregister<StockSalesDtlViewModel>();
            //SimpleIoc.Default.Unregister<StockSalesItemDtlViewModel>();
            //SimpleIoc.Default.Unregister<StockSalesLotNoDtlViewModel>();
            SimpleIoc.Default.Unregister<StockMovementLstViewModel>();
            SimpleIoc.Default.Unregister<StockMovementDtlViewModel>();
            SimpleIoc.Default.Unregister<StockMovementItemDtlViewModel>();
            SimpleIoc.Default.Unregister<StockMovementLotNoDtlViewModel>();
            SimpleIoc.Default.Unregister<StockInventoryLstViewModel>();
            SimpleIoc.Default.Unregister<StockInventoryDetailLstViewModel>();
        }
    }
}
