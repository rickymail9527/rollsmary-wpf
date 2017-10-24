using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class GetSpecialSMSWorkLstRt : BaseListRt {

        [DataMember]
        public DateTime? pDate { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pIsGen { get; set; }

        [DataMember]
        public long pUpdby { get; set; }

        [DataMember]
        public string pSetRowIDs { get; set; }

    }
}