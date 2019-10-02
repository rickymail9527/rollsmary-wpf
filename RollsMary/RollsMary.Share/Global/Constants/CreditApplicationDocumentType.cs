using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Share.Global.Constants
{
    public class CreditApplicationDocumentType
    {
        public const string MD_CONTRACT = "MD_CONTRACT";
        public const string MD_PROMISSORY = "MD_PROMISSORY";
        public const string MD_PROMISSORY_DOC = "MD_PROMISSORY_DOC";
        public const string MD_CHEQUE = "MD_CHEQUE";
        public const string MD_CHEQUE_DOC = "MD_CHEQUE_DOC";
        public static readonly string[] TYPE_LIST = new string[5]
            {MD_CONTRACT, MD_PROMISSORY, MD_PROMISSORY_DOC, MD_CHEQUE, MD_CHEQUE_DOC};
    }
}
