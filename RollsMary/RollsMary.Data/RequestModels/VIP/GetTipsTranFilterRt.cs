using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.VIP {
    public class GetTipsTranFilterRt : BaseListRt {

        [DataMember]
        public string wYearMth { get; set; }

        [DataMember]
        public string wRefNo { get; set; }

        [DataMember]
        public string wRegion { get; set; }

        [DataMember]
        public long wTipsTranUsrID { get; set; }

        [DataMember]
        public long wTipsTranAgentID { get; set; }

        [DataMember]
        public string wStatus { get; set; }

    }
}
