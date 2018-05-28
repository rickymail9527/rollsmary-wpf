

using RollsMary.Share.Models;

namespace RollsMary.DataTests.RequestModels {
    public class GetDocumentByCategoryTypeRt : BaseRt {
        public long pRefID { get; set; }
        public string pCatgory { get; set; }
        public string pType { get; set; }
        public int? pPageSize { get; set; }
        public int? pPageNum { get; set; }




    }
}
