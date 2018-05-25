namespace CRM.Inventory.InventoryService {
    partial class GetStockAdjustmentItemLstResult {             
        public bool wIsEnableConfirmQty { get; set; }

        private int _wConfirmQty;
        public int wConfirmQty {
            get { return _wConfirmQty; }
            set {
                if ((wOrgQty + value) >= 0) {
                    _wConfirmQty = value;
                }
                RaisePropertyChanged("wConfirmQty");
            }
        }

        private int _wOrgQty;
        public int wOrgQty {
            get { return _wOrgQty; }
            set {
                _wOrgQty = value;
                RaisePropertyChanged("wOrgQty");
            }
        }

    }
}
