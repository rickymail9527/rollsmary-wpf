using RollsMary.Share.Models;

namespace CRM.Share.Model {

    public class TaskSheetModel : ModelBase {
        public string pRelatedType { get; set; } = "";
        public string pRelateAgentCodeIn { get; set; } = "";
    }
}