using System;

namespace CRM.Share.Model {

    public class ClientInfo {
        public long RowID { get; set; }

        public long RefID { get; set; }

        public Int64 ClientDoc { get; set; }

        public DateTime CreatedDate { get; set; }

        public String TravelDoc { get; set; }

        public String Remark { get; set; }

        public String PlaceOfIssue { get; set; }

        public String AccountNo { get; set; }

        public DateTime ExpiryDate { get; set; }

        public DateTime BirthDate { get; set; }

        public long ClientID { get; set; }

        public string PersonName { get; set; }

        public string Status { get; set; }

        public String EngNamePinyan { get; set; }

        public String EnglishName { get; set; }

        public string CreatedBy { get; set; }

        public long RoomBookingNo { get; set; }

        public string RoomBookingRefNo { get; set; }

        public String TravelDocNo { get; set; }

        public long CasinoCard { get; set; }

        public long CName { get; set; }

        public string RoleName { get; set; }

        public string PersonTravelDocTypeName { get; set; }
    }
}