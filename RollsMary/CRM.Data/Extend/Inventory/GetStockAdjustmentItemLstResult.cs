using System.Runtime.Serialization;

namespace CRM.Data.DataContext.InventoryDataContext {
    public partial class GetStockAdjustmentItemLstResult {
        private long _TempRowID;
        
        [DataMember]
        public long TempRowID {
            get { return _TempRowID; }
            set { _TempRowID = value; }
        }
    }
}
