using RollsMary.Data.DataContext.WebApiOperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApiOperateDb {

    [DataContract]
    public class GetCustPhotoByDocumentRt : BaseListRt {

        [DataMember]
        public List<GetCustBlackListResult> pLst { get; set; }




    }
}