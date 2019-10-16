using RollsMary.Share.Models;

namespace RollsMary.Base.Model {
    public class EditAgentRemarkHisMessage : ModelBase {

      public long RowId { get; set; }

      public char pActionType { get; set; }

      public string AgentCodeIn { get; set; }
    }
}
