using CRM.Data.DataContext.ShareContext;
using RollsMary.Share.Models;
using System.Collections.Generic;

namespace CRM.Data.RequestModels.Share {
    public class SetTaskSheetUsr_ShareRt : BaseRt {
        public List<GetTaskSheetUsrLstResult> pData { get; set; }
    }
}
