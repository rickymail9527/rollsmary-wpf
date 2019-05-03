using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Master {
    [DataContract]
    public class GetRollingCentreSpecialSetLstRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public char? pStatus { get; set; }

    }
}
