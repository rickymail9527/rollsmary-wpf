namespace CRM.Inventory.InventoryService {
    public partial class GetStockInventoryLstResult {
        private bool __wIsSelectedField;
        public bool wIsSelected {
            get { return __wIsSelectedField; }
            set {
                if ((object.ReferenceEquals(this.__wIsSelectedField, value) != true)) {
                    this.__wIsSelectedField = value;
                    this.RaisePropertyChanged("wIsSelected");
                }
            }
        }

        public string wWarehouseName { get; set; }

        public string wItemName { get; set; }
    }
}
