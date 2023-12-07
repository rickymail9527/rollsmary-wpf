using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetCalendarInfoRt : BaseListRt {

        [DataMember]
        public long pRowID { get; set; }


    }
}