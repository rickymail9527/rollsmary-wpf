using System;

namespace RollsMary.Share.Models {

    public class NationModel {
        public string wAgentCodeIn { get; set; }

        public string wNationality { get; set; }

        public string wProvinceCode { get; set; }

        public string wCountyCode { get; set; }

        public string wCityCode { get; set; }

        public long wUpdBy { get; set; }

        public long wAuthBy { get; set; }

        public DateTime wUpdDt { get; set; }

        public string wActionType { get; set; }

        public int wRollCompNo { get; set; }

        public long wRollTranDtlRID { get; set; }

    }
}