using RollsMary.Data.DataContext.OperateDbContext;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {

    [DataContract]
    public class SetSMSDtlRt : BaseListRt {

        [DataMember]
        public GetSMSDtlResult pData { get; set; }
    }
}