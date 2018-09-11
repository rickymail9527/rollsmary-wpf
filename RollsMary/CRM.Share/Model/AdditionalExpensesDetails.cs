using System;
using System.Collections.Generic;

namespace CRM.Share.Model {

    public class AdditionalExpensesDetails {

        //关联客户消费
        public string wPersonRid { get; set; }

        public DateTime? wDebitDate { get; set; }

        public string wDebitServiceCounter { get; set; }

        public string wDebitAccount { get; set; }

        public string wAgentCode_Display { get; set; }

        public string wDebitClient { get; set; }

        public string wExpenseTypeName { get; set; }

        public string wExpenseSubtypeName { get; set; }

        public string wStatusName { get; set; }

        public string PaymentMethodName { get; set; }

        public long RowID { get; set; }

        public string wOrderNo { get; set; }

        public long wBookingId { get; set; }

        public long wRoomBookingRid { get; set; }
        public long wBookingRefRid { get; set; }

        public string wRefNo { get; set; }

        public long wExpenseType { get; set; }

        public long wExpenseSubtype { get; set; }

        public long wSpaRid { get; set; }

        public long wTravelAgencyRid { get; set; }

        public long wRestaurantRid { get; set; }

        public string wPaymentMethod { get; set; }

        public string wReceiptNo { get; set; }

        public decimal wExpAmt { get; set; }

        public decimal wTotalAmt { get; set; }

        public decimal wCost { get; set; }

        public string wCurrcode { get; set; }

        public string wCurrencyName { get; set; }

        public char wIsUseBlackCard { get; set; }

        public string wRemarks { get; set; }

        public DateTime wCrtDt { get; set; }

        public long wCrtBy { get; set; }

        public DateTime wUpdDt { get; set; }

        public long wUpdBy { get; set; }

        public string wBookingStatus { get; set; }

        public char wStatus { get; set; }

        public long wUnqualifiedRid { get; set; }

        public int wSeqNo { get; set; }

        public string wCreatedByCName { get; set; }

        public string wUpdByCName { get; set; }

        public DateTime wCancelDt { get; set; }
        public DateTime wCancelDebitDt { get; set; }
        public string wCancelReason { get; set; }
        public string wOtherReason { get; set; }
        public string wGiftReasonCd { get; set; }
        public AdditionalExpenseServiceCounter pAdditionalExpensesServiceCounter { get; set; }
        public List<VoucherDetails> pVoucherList { get; set; }
        public string wAgentCodeIn { get; set; }
    }
}