using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMS {

    [DataContract]
    public class GetLastRowDataWithNameRt : BaseSMSRt {

        [DataMember]
        public string pName { get; set; }
    }
}