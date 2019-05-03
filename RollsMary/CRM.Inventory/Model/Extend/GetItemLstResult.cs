namespace CRM.Inventory.InventoryService {
    partial class GetItemLstResult {     
        public string wCategoryName {get; set;}  
        public bool wIsChecked {
            get {
                if (wIsSerialItem == 'Y')
                    return true;
                return false;
            }
            set {                
                RaisePropertyChanged("wIsChecked");
            }
        }

    }
}
