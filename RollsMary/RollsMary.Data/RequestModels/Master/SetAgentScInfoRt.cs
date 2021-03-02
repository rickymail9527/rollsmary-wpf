using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class SetAgentScInfoRt : BaseRt {

        [DataMember]
        public long pRowID { get; set; }
    }
}