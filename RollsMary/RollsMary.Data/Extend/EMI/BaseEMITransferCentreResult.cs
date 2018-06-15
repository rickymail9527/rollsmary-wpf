using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.DataContext.EMIDataContext {

    public partial class SetUsrCapitalResult {
        private string _wTransferName;

        [DataMember]
        public string wTransferName {
            get {
                switch (wTransferType) {
                    case "CHIP":
                        if (wType == "B") {
                            return Lang.txtChipTranB;
                        } else {
                            return Lang.txtChipTranI;
                        }
                    case "IOU":
                        if (wType == "IOU") {
                            return Lang.typeChipRtnType_IOU;
                        } else {
                            return Lang.typeChipRtnType_CH;
                        }
                    case "SPIOU":
                        if (wType == "Y") {
                            return Lang.typeChipRtnType_Y;
                        } else {
                            return Lang.typeChipRtnType_F;
                        }
                    case "CASH":
                        return Lang.txtCash;

                    case "CAPITAL":
                        switch (wType) {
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

                            default:
                                return "";
                        }
                    case "IOUSTORE":
                        return Lang.global_txtIOUStore;
                    default:
                        return "";
                }
            }
            set { _wTransferName = value; }
        }
    }

    public partial class SetUsrChipTranWithdrawResult {
        private string _wTransferName;

        [DataMember]
        public string wTransferName {
            get {
                switch (wTransferType) {
                    case "CHIP":
                        if (wType == "B") {
                            return Lang.txtChipTranB;
                        } else {
                            return Lang.txtChipTranI;
                        }
                    case "IOU":
                        if (wType == "IOU") {
                            return Lang.typeChipRtnType_IOU;
                        } else {
                            return Lang.typeChipRtnType_CH;
                        }
                    case "SPIOU":
                        if (wType == "Y") {
                            return Lang.typeChipRtnType_Y;
                        } else {
                            return Lang.typeChipRtnType_F;
                        }
                    case "CASH":
                        return Lang.txtCash;

                    case "CAPITAL":
                        switch (wType) {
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

                            default:
                                return "";
                        }
                    case "IOUSTORE":
                        return Lang.global_txtIOUStore;
                    default:
                        return "";
                }
            }
            set { _wTransferName = value; }
        }
    }

    public partial class SetUsrChipTranEditResult {
        private string _wTransferName;

        [DataMember]
        public string wTransferName {
            get {
                switch (wTransferType) {
                    case "CHIP":
                        if (wType == "B") {
                            return Lang.txtChipTranB;
                        } else {
                            return Lang.txtChipTranI;
                        }
                    case "IOU":
                        if (wType == "IOU") {
                            return Lang.typeChipRtnType_IOU;
                        } else {
                            return Lang.typeChipRtnType_CH;
                        }
                    case "SPIOU":
                        if (wType == "Y") {
                            return Lang.typeChipRtnType_Y;
                        } else {
                            return Lang.typeChipRtnType_F;
                        }
                    case "CASH":
                        return Lang.txtCash;

                    case "CAPITAL":
                        switch (wType) {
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

                            default:
                                return "";
                        }
                    case "IOUSTORE":
                        return Lang.global_txtIOUStore;
                    default:
                        return "";
                }
            }
            set { _wTransferName = value; }
        }
    }
}
