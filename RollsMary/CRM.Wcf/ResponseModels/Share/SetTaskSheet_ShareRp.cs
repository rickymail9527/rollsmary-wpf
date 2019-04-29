using CRM.Data.DataContext.ShareContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace CRM.Wcf.ResponseModels.Share {
    public class SetTaskSheet_ShareRp : BaseRp {
        public List<SetTaskSheetResult> wLst { get; set; }
    }
}