using RollsMary.Share.Models;

namespace CRM.Master.Model {
    public class EditTaskSheetTypeMessage : ModelBase {
        public string wDepartmentCode { get; set; }
        public string wCode { get; set; }
        public char pActionType { get; set; }
    }
}
