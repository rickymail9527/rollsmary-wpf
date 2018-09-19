using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class OP_GetUsrListForOperateRt : BaseRt {

        [DataMember]
        public string pSerachText { get; set; }

    }
}
