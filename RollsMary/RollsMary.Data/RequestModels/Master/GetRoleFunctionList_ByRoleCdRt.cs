using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class GetRoleFunctionList_ByRoleCdRt : BaseRt {

        [DataMember]
        public string pRoleCd { get; set; }

        [DataMember]
        public long pRoleCid { get; set; }
    }
}