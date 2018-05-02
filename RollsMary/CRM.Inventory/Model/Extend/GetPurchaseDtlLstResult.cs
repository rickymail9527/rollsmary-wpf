namespace CRM.Inventory.InventoryService {
    partial class GetPurchaseDtlLstResult {
        public string wIsDenyDel { get; set; }
        public bool wIsEnableConfirmQty { get; set; }

        private int _wConfirmQty;
        public int wConfirmQty {
            get { return _wConfirmQty; }
            set {
                _wConfirmQty = System.Math.Abs(value);
                wBal = wQty - _wConfirmQty;
                RaisePropertyChanged("wConfirmQty");
                RaisePropertyChanged("wBal");
            }
        }
        private int _wBal;
        public int wBal {
            get { return _wBal; }
            set {
                _wBal = value;
                RaisePropertyChanged("wBal");
            }
        }
        private decimal _wTotalCost;
        public decimal wTotalCost {
            get { return wUnitCost * wQty; }
            set {
                _wTotalCost = value;
                RaisePropertyChanged("wTotalCost");
            }
        }

        public string wHandleStatusName { get; set; }

    }
}
