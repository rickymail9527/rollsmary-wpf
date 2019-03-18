using RollsMary.Share.Resources;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.SUNERP.TelebetContext {
    public partial class GetTelebetTranDtlTransferAllTranResult {
        private string _TransferName;

        [DataMember]
        public string TransferName {
            get {
                switch (TransferType) {
                    case "CHIP":
                        if (RecType == "B") {
                            return Lang.txtChipTranB;
                        } else {
                            return Lang.txtChipTranI;
                        }
                    case "IOU":
                        if (RecType == "IOU") {
                            return Lang.typeChipRtnType_IOU;
                        } else {
                            return Lang.typeChipRtnType_CH;
                        }
                    case "SPIOU":
                        if (RecType == "Y") {
                            return Lang.typeChipRtnType_Y;
                        } else {
                            return Lang.typeChipRtnType_F;
                        }
                    case "CASH":
                        return Lang.txtCash;

                    case "CAPITAL":
                        switch (RecType) {
                            case "M":
                                return Lang.typeCAPITALDTL_Core;

                            case "H":
                                return Lang.typeCAPITALTRAN_H_DTL_Core;

                            case "F":
                                return Lang.typeCAPITALTRAN_F_DTL_Core;

                            case "S":
                                return Lang.typeCAPITALTRAN_S_DTL_Core;

                            case "C":
                                return Lang.typeCAPITALTRAN_C_DTL_Core;

                            case "Y":
                                return Lang.typeCAPITALTRAN_Y_DTL_Core;

                            case "O":
                                return Lang.typeCAPITALTRAN_O_DTL_Core;
                            case "G":
                                return Lang.typeCAPITALTRAN_G_DTL_Core;

                            default:
                                return "";
                        }
                    default:
                        return "";
                }
            }
            set { _TransferName = value; }
        }
    }
}
