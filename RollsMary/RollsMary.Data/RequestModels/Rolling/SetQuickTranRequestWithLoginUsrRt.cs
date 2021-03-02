using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {
    [DataContract]
    public class SetQuickTranRequestWithLoginUsrRt : BaseRt {

        [DataMember]
        public int pCompNo { get; set; }
        [DataMember]
        public string pDeviceUID { get; set; }
        [DataMember]
        public List<long> pUsrRIDLst { get; set; }

    }
}
