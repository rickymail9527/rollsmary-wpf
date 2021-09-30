namespace RollsMary.Share.Models {

    public class UcCompanyModel {
        public long RowID { get; set; }

        public int wCompNo { get; set; }

        public string wCName { get; set; }

        public string wEName { get; set; }

        public string wShortName { get; set; }

        public int wSortSeq { get; set; }

        public string wCurrCode { get; set; }

        public string wLocation { get; set; }

        public string wCurrCodeAvailable { get; set; }

        public string wCurrCodeAvailableGrp { get; set; }

        public string wCageCodeIn { get; set; }

        public string wCageCName { get; set; }

        public short? wRoomId { get; set; }

        public string wLocationGrp { get; set; }
    }
}