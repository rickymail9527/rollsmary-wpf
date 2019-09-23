using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class SetRollingCentreSourceStatusRt : BaseRt {
        [DataMember]
        public string jsonString { get; set; }
        [DataMember]
        public string BaseJsonString { get; set; }
        [DataMember]
        public char ReturnResultSet { get; set; }

    }
}