using GalaSoft.MvvmLight;

namespace CRM.Inventory.InventoryService {
    public class GetStockMovementDtlResult : ViewModelBase {
        private long __rowID;
        public long RowID {
            get { return __rowID; }
            set { Set(() => RowID, ref __rowID, value); }
        }

        private long __wStockMovementRid;
        public long wStockMovementRid {
            get { return __wStockMovementRid; }
            set { Set(() => wStockMovementRid, ref __wStockMovementRid, value); }
        }

        private string __wSalesType;
        public string wSalesType {
            get { return __wSalesType; }
            set { Set(() => wSalesType, ref __wSalesType, value); }
        }

        private string __wAgentCodeIn;
        public string wAgentCodeIn {
            get { return __wAgentCodeIn; }
            set { Set(() => wAgentCodeIn, ref __wAgentCodeIn, value); }
        }

        private decimal __wTotalCostHKD;
        public decimal wTotalCostHKD {
            get { return __wTotalCostHKD; }
            set { Set(() => wTotalCostHKD, ref __wTotalCostHKD, value); }
        }

        private long __wItemRid;
        public long wItemRid {
            get { return __wItemRid; }
            set { Set(() => wItemRid, ref __wItemRid, value); }
        }

        private int __wItemQty;
        public int wItemQty {
            get { return __wItemQty; }
            set { Set(() => wItemQty, ref __wItemQty, value); }
        }

        private char __wStatus;
        public char wStatus {
            get { return __wStatus; }
            set { Set(() => wStatus, ref __wStatus, value); }
        }

        private long __wCrtBy;
        public long wCrtBy {
            get { return __wCrtBy; }
            set { Set(() => wCrtBy, ref __wCrtBy, value); }
        }

        private long __wUpdBy;
        public long wUpdBy {
            get { return __wUpdBy; }
            set { Set(() => wUpdBy, ref __wUpdBy, value); }
        }

        private string __recordState;
        public string RecordState {
            get { return __recordState; }
            set { Set(() => RecordState, ref __recordState, value); }
        }
    }
}
