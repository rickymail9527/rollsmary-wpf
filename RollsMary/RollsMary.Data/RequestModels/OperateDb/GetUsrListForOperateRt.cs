using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetUsrListForOperateRt : BaseRt {

        [DataMember]
        public string pSerachText { get; set; }

    }
}