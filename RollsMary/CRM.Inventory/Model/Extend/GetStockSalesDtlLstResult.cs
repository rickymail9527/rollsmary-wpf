namespace CRM.Inventory.InventoryService {
    partial class GetStockSalesDtlLstResult {
        private int _wOrgQty;
        private int _wUnSettledQty;
        private int _wConfirmQty;
        public string wItemName { get; set; }
        public bool wIsEnableDel { get; set; }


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
                if ((wOrgQty - value) >= 0 || wOrgQty == 0) {
                    _wConfirmQty = System.Math.Abs(value);
                }
                wUnSettledQty = wOrgQty - _wConfirmQty;
                RaisePropertyChanged("wConfirmQty");
                RaisePropertyChanged("wUnSettledQty");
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
