import prisma from "./prismaclient.js";

const ml= await prisma.analysisJob.deleteMany({
})
// data:{
//     userId:'fufa1',
//     clientCompanyName:'upari paray'
// }


console.log(ml);