using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {

    [DataContract]
    public class GetSMSMessageLangRt : BaseRt {

        [DataMember]
        public long? pRefRowID { get; set; }
    }
}