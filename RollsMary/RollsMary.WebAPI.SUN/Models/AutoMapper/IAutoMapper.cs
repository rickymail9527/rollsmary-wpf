using AutoMapper;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.SUN.Models.AutoMapper
{
    public interface IAutoMapper
    {
        IMapper Mapper { get; }
    }
}