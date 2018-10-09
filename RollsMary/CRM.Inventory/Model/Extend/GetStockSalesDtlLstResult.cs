namespace CRM.Inventory.InventoryService {
    partial class GetStockSalesDtlLstResult {
        private int _wOrgQty;
        private int _wUnSettledQty;
        private int _wConfirmQty;
        public string wItemName { get; set; }
        public bool wIsEnableDel { get; set; }
        public string wLotNoDisplay { get; set; }

        public int wUnSettledQty {
            get { return _wUnSettledQty; }
            set {
                _wUnSettledQty = value;
                RaisePropertyChanged("wUnSettledQty");
            }
        }
        public int wConfirmQty {
            get { return _wConfirmQty; }
            set {
                _wConfirmQty = value;
                RaisePropertyChanged("wConfirmQty");
            }
        }

        public int wOrgQty {
            get { return _wOrgQty; }
            set {
                _wOrgQty = value;
                RaisePropertyChanged("wOrgQty");
            }
        }

    }
}
