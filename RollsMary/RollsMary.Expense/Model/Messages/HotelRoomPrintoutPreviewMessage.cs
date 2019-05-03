using RollsMary.Base.Model.Messages;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Expense.Model.Messages {
    public class HotelRoomPrintoutPreviewMessage : PrintMessageBase{
        public List<HotelRoomItemModel> ItemLst { get; set; }
    }
    public class HotelRoomItemModel {
        public decimal wPrice { get; set; }
        public int wUnit { get; set; }
        public string wAgentCode { get; set; }
        public string wAgentCode_Old { get; set; }
        public string wAgentCName { get; set; }
        public string wCustName { get; set; }
        public string wRoomNo { get; set; }
        public string wVoucherNo { get; set; }
        public DateTime wRoomCheckInDt { get; set; }
        public DateTime wRoomDeptDt { get; set; }
        public DateTime wRoomBookDt { get; set; }
        public string wRemark { get; set; }
        public string wExpCName { get; set; }
        public string wUpdCName { get; set; }
    }
}
