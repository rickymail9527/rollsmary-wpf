using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetOperateTableHisListByRefNoRt : Share.Models.BaseRt {

        [DataMember]
        public string pRefNo { get; set; }
    }
}
