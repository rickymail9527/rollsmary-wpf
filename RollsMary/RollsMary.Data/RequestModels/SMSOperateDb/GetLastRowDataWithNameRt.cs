using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {

    [DataContract]
    public class GetLastRowDataWithNameRt : BaseSMSRt {

        [DataMember]
        public string pName { get; set; }
    }
}