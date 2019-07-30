using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {

    [DataContract]
    public class SetIOUTranRoveRefNoRt : BaseRt {

        [DataMember]
        public List<IOUTranRoveRefNoEx> pData { get; set; }

        [DataMember]
        public long? pUpdBy { get; set; }
    }

    [DataContract]
    public class IOUTranRoveRefNoEx {

        [DataMember]
        public long? RowID { get; set; }

        [DataMember]
        public string wRoveRefNo { get; set; }

    }
}
