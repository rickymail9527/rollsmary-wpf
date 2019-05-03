using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetFlowSetRt : BaseRt {

        [DataMember]
        public string pFlowCd { get; set; }

    }
}