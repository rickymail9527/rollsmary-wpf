using RollsMary.Base.Model;
using RollsMary.Share.Models;

namespace RollsMary.Master.Model {
    public class EditAgentCategoryMessage : ModelBase {

        public long RowId { get; set; }

        public char pActionType { get; set; }
    }
}
