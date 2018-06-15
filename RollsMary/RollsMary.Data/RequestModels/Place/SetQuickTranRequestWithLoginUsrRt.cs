using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class SetQuickTranRequestWithLoginUsrRt : BaseListRt {
        [DataMember]
        public int pCompNo { get; set; }
        [DataMember]
        public string pDeviceUID { get; set; }
        [DataMember]
        public List<long> pUsrRIDLst { get; set; }

    }
}
