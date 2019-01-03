using System.Xml.Serialization;

namespace RollsMary.Settlement.Model {
    public class SettleCommRateLstV3 {
        [XmlElement]
        public int wCompNo { get; set; }

        [XmlElement]
        public string wPlayType { get; set; }

        [XmlElement]
        public string wChipCode { get; set; }

        [XmlElement]
        public string wCurrCode { get; set; }

        [XmlElement]
        public string wShowType { get; set; }

        [XmlElement]
        public decimal? wCommRate_C { get; set; }

        [XmlElement]
        public decimal? wCommRate_S { get; set; }

        [XmlElement]
        public decimal? wCommRate_I { get; set; }

        [XmlElement]
        public decimal? wCommRate_CI { get; set; }

        [XmlElement]
        public decimal? wCommRate_MI { get; set; }

        [XmlElement]
        public decimal? wDrinkRate_C { get; set; }

        [XmlElement]
        public decimal? wDrinkRate_S { get; set; }

        [XmlElement]
        public decimal? wDrinkRate_I { get; set; }

        [XmlElement]
        public decimal? wDrinkRate_CI { get; set; }

        [XmlElement]
        public decimal? wDrinkRate_MI { get; set; }
        [XmlElement]
        public string wSettleCurrCode { get; set; }

        [XmlElement]
        public string wRefNo { get; set; }
    }
}
