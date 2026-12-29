# shellcheck shell=bash
# shellcheck disable=SC2034

# ----------------
#    LLVM tools
# ----------------

LLVM_CLANG=(
	clang
	clang-scan-deps
	lld

	llvm-ar
	llvm-cov
	llvm-cxxfilt
	llvm-dlltool
	llvm-dwp
	llvm-lib
	llvm-mca
	llvm-ml
	llvm-nm
	llvm-objcopy
	llvm-objdump
	llvm-pdbutil
	llvm-profdata
	llvm-profgen
	llvm-ranlib
	llvm-rc
	llvm-readobj
	llvm-size
	llvm-strings
	llvm-strip
	llvm-symbolizer
	llvm-windres

	bash-autocomplete
);
CLANG_TOOLS=(
	clangd
	clang-format
	clang-tidy
);
LLDB=(
	lldb
	lldb-dap
	liblldb
);

if [ "${LINK_DYNAMIC_LLVM}" = "ON" ]
then
	LLVM_CLANG+=(clang-cpp LLVM);
	CLANG_TOOLS+=(clang-cpp LLVM);
	LLDB+=(clang-cpp LLVM);
fi

# --------------------
#    LLVM libraries
# --------------------

CLANG_LIBRARIES=(clang-headers);

if [ "${DYNAMIC_LIBS}" = ON ]
then
	CLANG_LIBRARIES+=(libclang clang-cpp LLVM)
fi
if [ "${STATIC_LIBS}" = ON ]
then
	CLANG_LIBRARIES+=(
		libclang_static

		clangAnalysis
		clangAnalysisFlowSensitive
		clangAnalysisFlowSensitiveModels
		clangAnalysisLifetimeSafety
		clangAPINotes
		clangAST
		clangASTMatchers
		clangBasic
		clangCodeGen
		clangCrossTU
		clangDependencyScanning
		clangDirectoryWatcher
		clangDriver
		clangDynamicASTMatchers
		clangEdit
		clangExtractAPI
		clangFormat
		clangFrontend
		clangFrontendTool
		clangHandleCXX
		clangHandleLLVM
		clangIndex
		clangIndexSerialization
		clangInstallAPI
		clangInterpreter
		clangLex
		clangOptions
		clangParse
		clangRewrite
		clangRewriteFrontend
		clangScalableStaticAnalysisAnalyses
		clangScalableStaticAnalysisCore
		clangScalableStaticAnalysisFrontend
		clangScalableStaticAnalysisSourceTransformation
		clangScalableStaticAnalysisTool
		clangSema
		clangSerialization
		clangStaticAnalyzerCore
		clangStaticAnalyzerFrontend
		clangStaticAnalyzerCheckers
		clangSupport
		clangTooling
		clangToolingASTDiff
		clangToolingCore
		clangToolingInclusions
		clangToolingInclusionsStdlib
		clangToolingRefactoring
		clangToolingSyntax
		clangTransformer
		clangUnifiedSymbolResolution
	);
fi

LLVM_LIBRARIES=(llvm-headers);

if [ "${DYNAMIC_LIBS}" = ON ]
then
	LLVM_LIBRARIES+=(LLVM)
fi
if [ "${STATIC_LIBS}" = ON ]
then
	LLVM_LIBRARIES+=(
		LLVMABI
		LLVMAggressiveInstCombine
		LLVMAnalysis
		LLVMAsmParser
		LLVMAsmPrinter
		LLVMBinaryFormat
		LLVMBitReader
		LLVMBitstreamReader
		LLVMBitWriter
		LLVMCAS
		LLVMCFGuard
		LLVMCFIVerify
		LLVMCGData
		LLVMCodeGen
		LLVMCodeGenTypes
		LLVMCore
		LLVMCoroutines
		LLVMCoverage
		LLVMDebugInfoBTF
		LLVMDebugInfoCodeView
		LLVMDebuginfod
		LLVMDebugInfoDWARF
		LLVMDebugInfoDWARFLowLevel
		LLVMDebugInfoGSYM
		LLVMDebugInfoLogicalView
		LLVMDebugInfoMSF
		LLVMDebugInfoPDB
		LLVMDemangle
		LLVMDiff
		LLVMDlltoolDriver
		LLVMDTLTO
		LLVMDWARFCFIChecker
		LLVMDWARFLinker
		LLVMDWARFLinkerClassic
		LLVMDWARFLinkerParallel
		LLVMDWP
		LLVMExecutionEngine
		LLVMExegesis
		LLVMExegesisX86
		LLVMExtensions
		LLVMFileCheck
		LLVMFrontendAtomic
		LLVMFrontendDirective
		LLVMFrontendDriver
		LLVMFrontendHLSL
		LLVMFrontendOffloading
		LLVMFrontendOpenACC
		LLVMFrontendOpenMP
		LLVMFuzzerCLI
		LLVMFuzzMutate
		LLVMGlobalISel
		LLVMHipStdPar
		LLVMHTTP
		LLVMInstCombine
		LLVMInstrumentation
		LLVMInterfaceStub
		LLVMInterpreter
		LLVMipo
		LLVMIRPrinter
		LLVMIRReader
		LLVMJITLink
		LLVMLibDriver
		LLVMLineEditor
		LLVMLinker
		LLVMLTO
		LLVMMC
		LLVMMCA
		LLVMMCDisassembler
		LLVMMCJIT
		LLVMMCParser
		LLVMMIRParser
		LLVMObjCARCOpts
		LLVMObjCopy
		LLVMObject
		LLVMObjectYAML
		LLVMOptDriver
		LLVMOption
		LLVMOrcDebugging
		LLVMOrcJIT
		LLVMOrcShared
		LLVMOrcTargetProcess
		LLVMPasses
		LLVMPlugins
		LLVMProfileData
		LLVMRemarks
		LLVMRuntimeDyld
		LLVMSandboxIR
		LLVMScalarOpts
		LLVMSelectionDAG
		LLVMSupport
		LLVMSupportLSP
		LLVMSymbolize
		LLVMTableGen
		LLVMTableGenBasic
		LLVMTableGenCommon
		LLVMTarget
		LLVMTargetParser
		LLVMTelemetry
		LLVMTextAPI
		LLVMTextAPIBinaryReader
		LLVMTransformUtils
		LLVMUBAwareInterpreter
		LLVMVectorize
		LLVMWindowsDriver
		LLVMWindowsManifest
		LLVMX86AsmParser
		LLVMX86CodeGen
		LLVMX86Desc
		LLVMX86Disassembler
		LLVMX86Info
		LLVMX86TargetMCA
		LLVMXRay
	);
fi

# ------------------
#    LLVM runtime
# ------------------

if [ "${SYSTEM}" = lin ]
then
	COMPILER_BUILTINS=(builtins crt);
	SANITIZERS=(asan ubsan tsan lsan);
	SANITIZERS_COMPONENTS=(
		"clang_rt.asan-preinit-${LLVM_PLATFORM_NAME}"
		"clang_rt.asan-${LLVM_PLATFORM_NAME}"
		"clang_rt.asan_cxx-${LLVM_PLATFORM_NAME}"
		"clang_rt.asan_static-${LLVM_PLATFORM_NAME}"

		"clang_rt.ubsan_loop_detect-${LLVM_PLATFORM_NAME}"
		"clang_rt.ubsan_minimal-${LLVM_PLATFORM_NAME}"
		"clang_rt.ubsan_standalone-${LLVM_PLATFORM_NAME}"
		"clang_rt.ubsan_standalone_cxx-${LLVM_PLATFORM_NAME}"

		"clang_rt.lsan-${LLVM_PLATFORM_NAME}"

		"clang_rt.tsan-${LLVM_PLATFORM_NAME}"
		"clang_rt.tsan_cxx-${LLVM_PLATFORM_NAME}"
	);
else
	COMPILER_BUILTINS=(builtins);
	SANITIZERS=(asan ubsan);
	SANITIZERS_COMPONENTS=(
		"clang_rt.asan-dynamic-${LLVM_PLATFORM_NAME}"
		"clang_rt.asan_dynamic_runtime_thunk-${LLVM_PLATFORM_NAME}"

		"clang_rt.ubsan_standalone-${LLVM_PLATFORM_NAME}"
		"clang_rt.ubsan_standalone_cxx-${LLVM_PLATFORM_NAME}"
		"clang_rt.ubsan_loop_detect-${LLVM_PLATFORM_NAME}"
	);
fi