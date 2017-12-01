namespace CRM.Inventory.InventoryService {
    partial class GetStockMovementItemLstResult {             
        //public string wLotNo { get; set; }    
        public bool wIsEnableEdit { get; set; }
        public bool wIsEnableConfirmQty { get; set; }

        private int _wUnSettledQty;        
        public int wUnSettledQty {
            get { return _wUnSettledQty; }
            set {
                _wUnSettledQty = value;
                RaisePropertyChanged("wUnSettledQty");
            }
        }

        private int _wConfirmQty;
        public int wConfirmQty {
            get { return _wConfirmQty; }
            set {
                if ((wOrgQty - value) >= 0 || wOrgQty == 0) {
                    _wConfirmQty = System.Math.Abs(value);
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
