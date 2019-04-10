using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.SUNERP.TelebetContext {
    public partial class GetTelebetTranFundInRequestResult {
        private string _ChipType;
        [DataMember]
        public string ChipType {
            get {
                if (IsExtGrp == 'Y') {
                    _ChipType = "EG";
                } else if (RecType == "ADDCAPITAL") {
                    _ChipType = IsBPlay == "Y" ? "B" : "A";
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
                if (IsExtGrp == 'Y' || RecType == "ADDCAPITAL") {
                    return false;
                } else {
                    return true;
                }
            }
            set { }
        }


    }
}
