namespace RollsMary.Share.Models {

    public class GetCustWinLossTableStaffModel {

        public long RowID { get; set; }

        public System.Nullable<long> wTableRID { get; set; }

        public string wTableCodeIn { get; set; }


        public long wFollowBy { get; set; }

        public string wFollowByCName { get; set; }

        public long wOrgFollowBy { get; set; }

        public System.DateTime wStartDt { get; set; }

        public System.Nullable<System.DateTime> wEndDt { get; set; }

        public char wStatus { get; set; }

        public System.Nullable<System.DateTime> wUpdDt { get; set; }

        public System.Nullable<long> wAuthBy { get; set; }

        public string wRemark { get; set; }

    }
}