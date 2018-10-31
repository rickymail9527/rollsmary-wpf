using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Agent.AgentService {
    public partial class GetProfileAgent_MthEndListResult {
        public string wIsMthEndSetColor {
            get {
                if (this.wIsMthEndSet == "N") {
                    return "Red";
                } else {
                    return "#666666";
                }
            }
        }
        public string wIsSettleInstantSetColor {
            get {
                if (this.wIsSettleInstantSet == "N") {
                    return "Red";
                } else {
                    return "#666666";
                }
            }
        }
        public string wIsPointSetColor {
            get {
                if (this.wIsPointSet == "N") {
                    return "Red";
                } else {
                    return "#666666";
                }
            }
        }
        public string wIsBPlaySetColor {
            get {
                if (this.wIsBPlaySet == "N") {
                    return "Red";
                } else {
                    return "#666666";
                }
            }
        }
        public string wIsPenaltySetColor {
            get {
                if (this.wIsPenaltySet == "N") {
                    return "Red";
                } else {
                    return "#666666";
                }
            }
        }
    }
}
