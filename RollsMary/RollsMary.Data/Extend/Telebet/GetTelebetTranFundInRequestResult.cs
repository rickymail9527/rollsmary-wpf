using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.SUNERP.TelebetContext {
    public partial class GetTelebetTranFundInRequestResult {
        private string _ChipType;
        [DataMember]
        public string ChipType {
            get {
                if (IsExtGrp == 'Y') {
                    _ChipType = "EG";
                } /*else if (RecType == "ADDCAPITAL") {
                    _ChipType = IsBPlay == "Y" ? "SECRET" : "AB";
                }*/ else if (PlayType == "SECRET") {
                    _ChipType = "SECRET";
                } else if (PlayType == "ABPLAY") {
                    _ChipType = "AB";
                }

                return _ChipType;
            }
            set {
                _ChipType = value;
            }
        }

        [DataMember]
        public bool IsEnableChipType {
            get {
                if (IsExtGrp == 'Y') {
                    return false;
                } else if (PlayType == "ABPLAY" || PlayType == "SECRET") {
                    return false;
                } else {
                    return true;
                }
            }
            set { }
        }


    }
}
