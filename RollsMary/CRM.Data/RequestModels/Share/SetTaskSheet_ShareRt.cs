using CRM.Data.DataContext.ShareContext;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace CRM.Data.RequestModels.Share {
    public class SetTaskSheet_ShareRt : BaseRt{
        public List<GetTaskSheetResult> pData { get; set; }
    }
}
