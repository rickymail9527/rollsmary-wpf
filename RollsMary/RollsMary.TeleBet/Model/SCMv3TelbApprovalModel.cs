using RollsMary.Share.Models;

namespace RollsMary.TeleBet.Model {
    public class SCMv3TelbApprovalModel : ModelBase {
        public long wTelebetTranDtlRowID { get; set; }
        /// <summary>
        ///2019-03-10 R#56560 修改 ：B數單加彩的話，讓Save Button可以按(按Save的作用是爲了跳過去，這個版面不做任何實質的Save)
        /// </summary>
        public string RecType { get; set; }
    }
}
