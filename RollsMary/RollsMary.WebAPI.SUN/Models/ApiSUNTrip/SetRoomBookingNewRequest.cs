namespace RollsMary.WebAPI.SUN.Models.ApiSUNTrip {
    public class SetRoomBookingNewRequestRt {
        public long requestRid { get; set; }
        public string sunTripNo { get; set; }
        public string remark { get; set; }
        public string currency { get; set; }
        public decimal amount { get; set; }
        public string status { get; set; }
        public string statusName { get; set; }
    }
}