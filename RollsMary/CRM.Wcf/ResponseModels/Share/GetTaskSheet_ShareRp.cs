using CRM.Data.DataContext.ShareContext;

namespace CRM.Wcf.ResponseModels.Share {
    public class GetTaskSheet_ShareRp : BaseRp {
        public GetTaskSheetResult wLst { get; set; }
    }
}