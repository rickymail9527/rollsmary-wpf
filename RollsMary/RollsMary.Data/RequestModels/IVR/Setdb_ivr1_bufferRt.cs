using RollsMary.Data.DataContext.IVRContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.IVR {

    [DataContract]
    public class Setdb_ivr1_bufferRt {

        [DataMember]
        public char? bActionType { get; set; }

        [DataMember]
        public string bNonceToken { get; set; }

        [DataMember]
        public int? bMainCompNo { get; set; }

        [DataMember]
        public List<GetPasswordByTokenResult> pIVRData { get; set; }
    }
}