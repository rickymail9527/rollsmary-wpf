using System;

namespace RollsMary.Share.Models {

    public class HotelModel {
        public long RowID { get; set; }

        public string wLineGrp { get; set; }

        public string wCName { get; set; }

        public string wEName { get; set; }

        public string wJapanName { get; set; }

        public string wKoreaName { get; set; }

        public string wThaiName { get; set; }

        public string wCountryCode { get; set; }

        public char wIsExternal { get; set; }

        public long wParentHotelRID { get; set; }

        public string wCurrCode { get; set; }

        public string wSearchKey { get; set; }

        public string wAddress { get; set; }

        public string wRemark { get; set; }

        public int wSortSeqNo { get; set; }

        public char wStatus { get; set; }

        public long wUpdBy { get; set; }

        public DateTime wUpdDt { get; set; }
    }
}