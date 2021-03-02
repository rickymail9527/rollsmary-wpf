using System.Threading.Tasks;
using ToolsBox.SMSService;

namespace ToolsBox.Service {

    public interface ISMSRepository {

        Task<GetSMSLvl1TemplateRp> GetSMSLvl1Template(string pTemplateType, int pRecipientType, string LangType, int pPageSize, int pPageNum);
        Task<GetSMSLvl2TemplateRp> GetSMSLvl2Template(string pTemplateType, int pRecipientType, string LangType, int pPageSize, int pPageNum);
        Task<GetSMSLvl3TemplateRp> GetSMSLvl3Template(string pTemplateType, int pRecipientType, string LangType, int pPageSize, int pPageNum);
        Task<GetDataTableRp> GetLastRowDataWithName(string pName);
        Task<GetDataTableRp> GetDataWithStoredProcedure(string pStoreProcedureName, long pRowID);
    }
}