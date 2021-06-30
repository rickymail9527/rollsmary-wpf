using System.Runtime.Serialization;

namespace CRM.Data.DataContext.BookingDataContext {

    public partial class GetAgentChipsByCage_CRMResult {
        private decimal _wWithdrawAmt_Store = 0;
        private decimal _wWithdrawAmt_Store_CC = 0;
        private decimal _wWithdrawAmt_Store_CH = 0;
        private decimal _wWithdrawAmt_Win_R = 0;
        private decimal _wWithdrawAmt_Win_C = 0;
        private decimal _wWithdrawAmt_Win = 0;

        private decimal _wWithdrawAmt_Store_New = 0;
        private decimal _wWithdrawAmt_Store_CC_New = 0;
        private decimal _wWithdrawAmt_Store_CH_New = 0;
        private decimal _wWithdrawAmt_Win_R_New = 0;
        private decimal _wWithdrawAmt_Win_C_New = 0;
        private decimal _wWithdrawAmt_Win_New = 0;

        private decimal _wWithdrawAmt_DiscountChip = 0;
        private decimal _wWithdrawAmt_Can_Exchange_DiscountChip = 0;


        [DataMember]
        public decimal wWithdrawAmt_Store { get { return _wWithdrawAmt_Store; } set { _wWithdrawAmt_Store = value; } }
        [DataMember]
        public decimal wWithdrawAmt_Store_CC { get { return _wWithdrawAmt_Store_CC; } set { _wWithdrawAmt_Store_CC = value; } }
        [DataMember]
        public decimal wWithdrawAmt_Store_CH { get { return _wWithdrawAmt_Store_CH; } set { _wWithdrawAmt_Store_CH = value; } }
        [DataMember]
        public decimal wWithdrawAmt_Win_R { get { return _wWithdrawAmt_Win_R; } set { _wWithdrawAmt_Win_R = value; } }
        [DataMember]
        public decimal wWithdrawAmt_Win_C { get { return _wWithdrawAmt_Win_C; } set { _wWithdrawAmt_Win_C = value; } }
        [DataMember]
        public decimal wWithdrawAmt_Win { get { return _wWithdrawAmt_Win; } set { _wWithdrawAmt_Win = value; } }

        [DataMember]
        public decimal wWithdrawAmt_Store_New { get { return _wWithdrawAmt_Store_New; } set { _wWithdrawAmt_Store_New = value; } }
        [DataMember]
        public decimal wWithdrawAmt_Store_CC_New { get { return _wWithdrawAmt_Store_CC_New; } set { _wWithdrawAmt_Store_CC_New = value; } }
        [DataMember]
        public decimal wWithdrawAmt_Store_CH_New { get { return _wWithdrawAmt_Store_CH_New; } set { _wWithdrawAmt_Store_CH_New = value; } }
        [DataMember]
        public decimal wWithdrawAmt_Win_R_New { get { return _wWithdrawAmt_Win_R_New; } set { _wWithdrawAmt_Win_R_New = value; } }
        [DataMember]
        public decimal wWithdrawAmt_Win_C_New { get { return _wWithdrawAmt_Win_C_New; } set { _wWithdrawAmt_Win_C_New = value; } }
        [DataMember]
        public decimal wWithdrawAmt_Win_New { get { return _wWithdrawAmt_Win_New; } set { _wWithdrawAmt_Win_New = value; } }


        [DataMember]
        public decimal wWithdrawAmt_DiscountChip { get { return _wWithdrawAmt_DiscountChip; } set { _wWithdrawAmt_DiscountChip = value; } }

        [DataMember]
        public decimal wWithdrawAmt_Can_Exchange_DiscountChip { get { return wBAmount_S_Cash_New + wBAmount_W_Comm_New + wBAmount_W_Win_New; } set { _wWithdrawAmt_Can_Exchange_DiscountChip = value; } }
    }
}