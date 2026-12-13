; Auto-generated x64 ABI-safe lazy-init proxy stubs for System32\wininet.dll (327 exports)
; Fast path: 2 instructions (cmp + je + jmp), zero stack/register touch.
; Cold path: preserves all volatile integer & XMM arg regs, 16-byte stack aligned.

EXTERN g_proxyFastPath:DWORD
EXTERN WininetProxy_EnsureLoadedAndInit:PROC

EXTERN p_ord_101:QWORD
EXTERN p_ord_102:QWORD
EXTERN p_ord_103:QWORD
EXTERN p_ord_104:QWORD
EXTERN p_ord_105:QWORD
EXTERN p_ord_106:QWORD
EXTERN p_ord_107:QWORD
EXTERN p_ord_108:QWORD
EXTERN p_ord_109:QWORD
EXTERN p_ord_110:QWORD
EXTERN p_ord_111:QWORD
EXTERN p_ord_112:QWORD
EXTERN p_ord_113:QWORD
EXTERN p_ord_114:QWORD
EXTERN p_ord_115:QWORD
EXTERN p_ord_116:QWORD
EXTERN p_ord_117:QWORD
EXTERN p_ord_118:QWORD
EXTERN p_ord_119:QWORD
EXTERN p_ord_120:QWORD
EXTERN p_ord_121:QWORD
EXTERN p_ord_122:QWORD
EXTERN p_ord_123:QWORD
EXTERN p_ord_124:QWORD
EXTERN p_ord_125:QWORD
EXTERN p_ord_126:QWORD
EXTERN p_ord_127:QWORD
EXTERN p_ord_128:QWORD
EXTERN p_ord_129:QWORD
EXTERN p_ord_130:QWORD
EXTERN p_ord_131:QWORD
EXTERN p_ord_132:QWORD
EXTERN p_ord_133:QWORD
EXTERN p_ord_134:QWORD
EXTERN p_ord_135:QWORD
EXTERN p_ord_136:QWORD
EXTERN p_ord_137:QWORD
EXTERN p_ord_138:QWORD
EXTERN p_ord_139:QWORD
EXTERN p_ord_140:QWORD
EXTERN p_ord_141:QWORD
EXTERN p_ord_142:QWORD
EXTERN p_ord_143:QWORD
EXTERN p_ord_144:QWORD
EXTERN p_ord_145:QWORD
EXTERN p_ord_146:QWORD
EXTERN p_ord_147:QWORD
EXTERN p_ord_148:QWORD
EXTERN p_ord_149:QWORD
EXTERN p_ord_150:QWORD
EXTERN p_ord_151:QWORD
EXTERN p_ord_152:QWORD
EXTERN p_ord_153:QWORD
EXTERN p_ord_154:QWORD
EXTERN p_ord_155:QWORD
EXTERN p_ord_156:QWORD
EXTERN p_ord_157:QWORD
EXTERN p_ord_158:QWORD
EXTERN p_ord_159:QWORD
EXTERN p_ord_160:QWORD
EXTERN p_ord_161:QWORD
EXTERN p_ord_162:QWORD
EXTERN p_ord_163:QWORD
EXTERN p_ord_164:QWORD
EXTERN p_ord_165:QWORD
EXTERN p_ord_166:QWORD
EXTERN p_ord_167:QWORD
EXTERN p_ord_168:QWORD
EXTERN p_ord_169:QWORD
EXTERN p_ord_170:QWORD
EXTERN p_ord_171:QWORD
EXTERN p_ord_172:QWORD
EXTERN p_ord_173:QWORD
EXTERN p_ord_174:QWORD
EXTERN p_ord_175:QWORD
EXTERN p_ord_176:QWORD
EXTERN p_ord_177:QWORD
EXTERN p_ord_178:QWORD
EXTERN p_ord_179:QWORD
EXTERN p_ord_180:QWORD
EXTERN p_ord_181:QWORD
EXTERN p_ord_182:QWORD
EXTERN p_ord_183:QWORD
EXTERN p_ord_184:QWORD
EXTERN p_ord_185:QWORD
EXTERN p_ord_186:QWORD
EXTERN p_ord_187:QWORD
EXTERN p_ord_188:QWORD
EXTERN p_ord_189:QWORD
EXTERN p_ord_190:QWORD
EXTERN p_ord_191:QWORD
EXTERN p_ord_192:QWORD
EXTERN p_ord_193:QWORD
EXTERN p_ord_194:QWORD
EXTERN p_ord_195:QWORD
EXTERN p_ord_196:QWORD
EXTERN p_ord_197:QWORD
EXTERN p_ord_198:QWORD
EXTERN p_ord_199:QWORD
EXTERN p_ord_200:QWORD
EXTERN p_ord_201:QWORD
EXTERN p_ord_202:QWORD
EXTERN p_ord_203:QWORD
EXTERN p_ord_204:QWORD
EXTERN p_ord_205:QWORD
EXTERN p_ord_206:QWORD
EXTERN p_ord_207:QWORD
EXTERN p_ord_208:QWORD
EXTERN p_ord_209:QWORD
EXTERN p_ord_210:QWORD
EXTERN p_ord_211:QWORD
EXTERN p_ord_212:QWORD
EXTERN p_ord_213:QWORD
EXTERN p_ord_214:QWORD
EXTERN p_ord_215:QWORD
EXTERN p_ord_216:QWORD
EXTERN p_ord_217:QWORD
EXTERN p_ord_218:QWORD
EXTERN p_ord_219:QWORD
EXTERN p_ord_220:QWORD
EXTERN p_ord_221:QWORD
EXTERN p_ord_222:QWORD
EXTERN p_ord_223:QWORD
EXTERN p_ord_224:QWORD
EXTERN p_ord_225:QWORD
EXTERN p_ord_226:QWORD
EXTERN p_ord_227:QWORD
EXTERN p_ord_228:QWORD
EXTERN p_ord_229:QWORD
EXTERN p_ord_230:QWORD
EXTERN p_ord_231:QWORD
EXTERN p_ord_232:QWORD
EXTERN p_ord_233:QWORD
EXTERN p_ord_234:QWORD
EXTERN p_ord_235:QWORD
EXTERN p_ord_236:QWORD
EXTERN p_ord_237:QWORD
EXTERN p_ord_238:QWORD
EXTERN p_ord_239:QWORD
EXTERN p_ord_240:QWORD
EXTERN p_ord_241:QWORD
EXTERN p_ord_242:QWORD
EXTERN p_ord_243:QWORD
EXTERN p_ord_244:QWORD
EXTERN p_ord_245:QWORD
EXTERN p_ord_246:QWORD
EXTERN p_ord_247:QWORD
EXTERN p_ord_248:QWORD
EXTERN p_ord_249:QWORD
EXTERN p_ord_250:QWORD
EXTERN p_ord_251:QWORD
EXTERN p_ord_252:QWORD
EXTERN p_ord_253:QWORD
EXTERN p_ord_254:QWORD
EXTERN p_ord_255:QWORD
EXTERN p_ord_256:QWORD
EXTERN p_ord_257:QWORD
EXTERN p_ord_258:QWORD
EXTERN p_ord_259:QWORD
EXTERN p_ord_260:QWORD
EXTERN p_ord_261:QWORD
EXTERN p_ord_262:QWORD
EXTERN p_ord_263:QWORD
EXTERN p_ord_264:QWORD
EXTERN p_ord_265:QWORD
EXTERN p_ord_266:QWORD
EXTERN p_ord_267:QWORD
EXTERN p_ord_268:QWORD
EXTERN p_ord_269:QWORD
EXTERN p_ord_270:QWORD
EXTERN p_ord_271:QWORD
EXTERN p_ord_272:QWORD
EXTERN p_ord_273:QWORD
EXTERN p_ord_274:QWORD
EXTERN p_ord_275:QWORD
EXTERN p_ord_276:QWORD
EXTERN p_ord_277:QWORD
EXTERN p_ord_278:QWORD
EXTERN p_ord_279:QWORD
EXTERN p_ord_280:QWORD
EXTERN p_ord_281:QWORD
EXTERN p_ord_282:QWORD
EXTERN p_ord_283:QWORD
EXTERN p_ord_284:QWORD
EXTERN p_ord_285:QWORD
EXTERN p_ord_286:QWORD
EXTERN p_ord_287:QWORD
EXTERN p_ord_288:QWORD
EXTERN p_ord_289:QWORD
EXTERN p_ord_290:QWORD
EXTERN p_ord_291:QWORD
EXTERN p_ord_292:QWORD
EXTERN p_ord_293:QWORD
EXTERN p_ord_294:QWORD
EXTERN p_ord_295:QWORD
EXTERN p_ord_296:QWORD
EXTERN p_ord_297:QWORD
EXTERN p_ord_298:QWORD
EXTERN p_ord_299:QWORD
EXTERN p_ord_300:QWORD
EXTERN p_ord_301:QWORD
EXTERN p_ord_302:QWORD
EXTERN p_ord_303:QWORD
EXTERN p_ord_304:QWORD
EXTERN p_ord_305:QWORD
EXTERN p_ord_306:QWORD
EXTERN p_ord_307:QWORD
EXTERN p_ord_308:QWORD
EXTERN p_ord_309:QWORD
EXTERN p_ord_310:QWORD
EXTERN p_ord_311:QWORD
EXTERN p_ord_312:QWORD
EXTERN p_ord_313:QWORD
EXTERN p_ord_314:QWORD
EXTERN p_ord_315:QWORD
EXTERN p_ord_316:QWORD
EXTERN p_ord_317:QWORD
EXTERN p_ord_318:QWORD
EXTERN p_ord_319:QWORD
EXTERN p_ord_320:QWORD
EXTERN p_ord_321:QWORD
EXTERN p_ord_322:QWORD
EXTERN p_ord_323:QWORD
EXTERN p_ord_324:QWORD
EXTERN p_ord_325:QWORD
EXTERN p_ord_326:QWORD
EXTERN p_ord_327:QWORD
EXTERN p_ord_328:QWORD
EXTERN p_ord_329:QWORD
EXTERN p_ord_330:QWORD
EXTERN p_ord_331:QWORD
EXTERN p_ord_332:QWORD
EXTERN p_ord_333:QWORD
EXTERN p_ord_334:QWORD
EXTERN p_ord_335:QWORD
EXTERN p_ord_336:QWORD
EXTERN p_ord_337:QWORD
EXTERN p_ord_338:QWORD
EXTERN p_ord_339:QWORD
EXTERN p_ord_340:QWORD
EXTERN p_ord_341:QWORD
EXTERN p_ord_342:QWORD
EXTERN p_ord_343:QWORD
EXTERN p_ord_344:QWORD
EXTERN p_ord_345:QWORD
EXTERN p_ord_346:QWORD
EXTERN p_ord_347:QWORD
EXTERN p_ord_348:QWORD
EXTERN p_ord_349:QWORD
EXTERN p_ord_350:QWORD
EXTERN p_ord_351:QWORD
EXTERN p_ord_352:QWORD
EXTERN p_ord_353:QWORD
EXTERN p_ord_354:QWORD
EXTERN p_ord_355:QWORD
EXTERN p_ord_356:QWORD
EXTERN p_ord_357:QWORD
EXTERN p_ord_358:QWORD
EXTERN p_ord_359:QWORD
EXTERN p_ord_360:QWORD
EXTERN p_ord_361:QWORD
EXTERN p_ord_362:QWORD
EXTERN p_ord_363:QWORD
EXTERN p_ord_364:QWORD
EXTERN p_ord_365:QWORD
EXTERN p_ord_366:QWORD
EXTERN p_ord_367:QWORD
EXTERN p_ord_368:QWORD
EXTERN p_ord_369:QWORD
EXTERN p_ord_370:QWORD
EXTERN p_ord_371:QWORD
EXTERN p_ord_372:QWORD
EXTERN p_ord_373:QWORD
EXTERN p_ord_374:QWORD
EXTERN p_ord_375:QWORD
EXTERN p_ord_376:QWORD
EXTERN p_ord_377:QWORD
EXTERN p_ord_378:QWORD
EXTERN p_ord_379:QWORD
EXTERN p_ord_380:QWORD
EXTERN p_ord_381:QWORD
EXTERN p_ord_382:QWORD
EXTERN p_ord_383:QWORD
EXTERN p_ord_384:QWORD
EXTERN p_ord_385:QWORD
EXTERN p_ord_386:QWORD
EXTERN p_ord_387:QWORD
EXTERN p_ord_388:QWORD
EXTERN p_ord_389:QWORD
EXTERN p_ord_390:QWORD
EXTERN p_ord_391:QWORD
EXTERN p_ord_392:QWORD
EXTERN p_ord_393:QWORD
EXTERN p_ord_394:QWORD
EXTERN p_ord_395:QWORD
EXTERN p_ord_396:QWORD
EXTERN p_ord_397:QWORD
EXTERN p_ord_398:QWORD
EXTERN p_ord_399:QWORD
EXTERN p_ord_400:QWORD
EXTERN p_ord_401:QWORD
EXTERN p_ord_402:QWORD
EXTERN p_ord_403:QWORD
EXTERN p_ord_404:QWORD
EXTERN p_ord_405:QWORD
EXTERN p_ord_406:QWORD
EXTERN p_ord_407:QWORD
EXTERN p_ord_408:QWORD
EXTERN p_ord_409:QWORD
EXTERN p_ord_410:QWORD
EXTERN p_ord_411:QWORD
EXTERN p_ord_412:QWORD
EXTERN p_ord_413:QWORD
EXTERN p_ord_414:QWORD
EXTERN p_ord_415:QWORD
EXTERN p_ord_416:QWORD
EXTERN p_ord_417:QWORD
EXTERN p_ord_418:QWORD
EXTERN p_ord_419:QWORD
EXTERN p_ord_420:QWORD
EXTERN p_ord_421:QWORD
EXTERN p_ord_422:QWORD
EXTERN p_ord_423:QWORD
EXTERN p_ord_424:QWORD
EXTERN p_ord_425:QWORD
EXTERN p_ord_426:QWORD
EXTERN p_ord_427:QWORD

.code

ALIGN 16
ProxyColdDispatch PROC
    ; Entry: RSP = 16n + 8, R11 = &p_<sym_id>
    sub     rsp, 0C8h               ; RSP = 16k (aligned)
    mov     qword ptr [rsp+20h], rcx
    mov     qword ptr [rsp+28h], rdx
    mov     qword ptr [rsp+30h], r8
    mov     qword ptr [rsp+38h], r9
    mov     qword ptr [rsp+40h], r10
    mov     qword ptr [rsp+48h], r11
    mov     qword ptr [rsp+50h], rax
    movaps  xmmword ptr [rsp+60h], xmm0
    movaps  xmmword ptr [rsp+70h], xmm1
    movaps  xmmword ptr [rsp+80h], xmm2
    movaps  xmmword ptr [rsp+90h], xmm3
    movaps  xmmword ptr [rsp+0A0h], xmm4
    movaps  xmmword ptr [rsp+0B0h], xmm5
    call    WininetProxy_EnsureLoadedAndInit
    movaps  xmm0, xmmword ptr [rsp+60h]
    movaps  xmm1, xmmword ptr [rsp+70h]
    movaps  xmm2, xmmword ptr [rsp+80h]
    movaps  xmm3, xmmword ptr [rsp+90h]
    movaps  xmm4, xmmword ptr [rsp+0A0h]
    movaps  xmm5, xmmword ptr [rsp+0B0h]
    mov     rax, qword ptr [rsp+50h]
    mov     r11, qword ptr [rsp+48h]
    mov     r10, qword ptr [rsp+40h]
    mov     r9,  qword ptr [rsp+38h]
    mov     r8,  qword ptr [rsp+30h]
    mov     rdx, qword ptr [rsp+28h]
    mov     rcx, qword ptr [rsp+20h]
    mov     r11, qword ptr [r11]
    add     rsp, 0C8h
    test    r11, r11
    jz      ProxyColdFail
    jmp     r11
ProxyColdFail:
    xor     eax, eax
    ret
ProxyColdDispatch ENDP

PUBLIC proxy_ord_101
ALIGN 16
proxy_ord_101 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_101
    jmp     qword ptr [p_ord_101]
cold_ord_101:
    lea     r11, [p_ord_101]
    jmp     ProxyColdDispatch
proxy_ord_101 ENDP

PUBLIC proxy_ord_102
ALIGN 16
proxy_ord_102 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_102
    jmp     qword ptr [p_ord_102]
cold_ord_102:
    lea     r11, [p_ord_102]
    jmp     ProxyColdDispatch
proxy_ord_102 ENDP

PUBLIC proxy_ord_103
ALIGN 16
proxy_ord_103 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_103
    jmp     qword ptr [p_ord_103]
cold_ord_103:
    lea     r11, [p_ord_103]
    jmp     ProxyColdDispatch
proxy_ord_103 ENDP

PUBLIC proxy_ord_104
ALIGN 16
proxy_ord_104 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_104
    jmp     qword ptr [p_ord_104]
cold_ord_104:
    lea     r11, [p_ord_104]
    jmp     ProxyColdDispatch
proxy_ord_104 ENDP

PUBLIC proxy_ord_105
ALIGN 16
proxy_ord_105 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_105
    jmp     qword ptr [p_ord_105]
cold_ord_105:
    lea     r11, [p_ord_105]
    jmp     ProxyColdDispatch
proxy_ord_105 ENDP

PUBLIC proxy_ord_106
ALIGN 16
proxy_ord_106 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_106
    jmp     qword ptr [p_ord_106]
cold_ord_106:
    lea     r11, [p_ord_106]
    jmp     ProxyColdDispatch
proxy_ord_106 ENDP

PUBLIC proxy_ord_107
ALIGN 16
proxy_ord_107 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_107
    jmp     qword ptr [p_ord_107]
cold_ord_107:
    lea     r11, [p_ord_107]
    jmp     ProxyColdDispatch
proxy_ord_107 ENDP

PUBLIC proxy_ord_108
ALIGN 16
proxy_ord_108 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_108
    jmp     qword ptr [p_ord_108]
cold_ord_108:
    lea     r11, [p_ord_108]
    jmp     ProxyColdDispatch
proxy_ord_108 ENDP

PUBLIC proxy_ord_109
ALIGN 16
proxy_ord_109 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_109
    jmp     qword ptr [p_ord_109]
cold_ord_109:
    lea     r11, [p_ord_109]
    jmp     ProxyColdDispatch
proxy_ord_109 ENDP

PUBLIC proxy_ord_110
ALIGN 16
proxy_ord_110 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_110
    jmp     qword ptr [p_ord_110]
cold_ord_110:
    lea     r11, [p_ord_110]
    jmp     ProxyColdDispatch
proxy_ord_110 ENDP

PUBLIC proxy_ord_111
ALIGN 16
proxy_ord_111 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_111
    jmp     qword ptr [p_ord_111]
cold_ord_111:
    lea     r11, [p_ord_111]
    jmp     ProxyColdDispatch
proxy_ord_111 ENDP

PUBLIC proxy_ord_112
ALIGN 16
proxy_ord_112 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_112
    jmp     qword ptr [p_ord_112]
cold_ord_112:
    lea     r11, [p_ord_112]
    jmp     ProxyColdDispatch
proxy_ord_112 ENDP

PUBLIC proxy_ord_113
ALIGN 16
proxy_ord_113 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_113
    jmp     qword ptr [p_ord_113]
cold_ord_113:
    lea     r11, [p_ord_113]
    jmp     ProxyColdDispatch
proxy_ord_113 ENDP

PUBLIC proxy_ord_114
ALIGN 16
proxy_ord_114 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_114
    jmp     qword ptr [p_ord_114]
cold_ord_114:
    lea     r11, [p_ord_114]
    jmp     ProxyColdDispatch
proxy_ord_114 ENDP

PUBLIC proxy_ord_115
ALIGN 16
proxy_ord_115 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_115
    jmp     qword ptr [p_ord_115]
cold_ord_115:
    lea     r11, [p_ord_115]
    jmp     ProxyColdDispatch
proxy_ord_115 ENDP

PUBLIC proxy_ord_116
ALIGN 16
proxy_ord_116 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_116
    jmp     qword ptr [p_ord_116]
cold_ord_116:
    lea     r11, [p_ord_116]
    jmp     ProxyColdDispatch
proxy_ord_116 ENDP

PUBLIC proxy_ord_117
ALIGN 16
proxy_ord_117 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_117
    jmp     qword ptr [p_ord_117]
cold_ord_117:
    lea     r11, [p_ord_117]
    jmp     ProxyColdDispatch
proxy_ord_117 ENDP

PUBLIC proxy_ord_118
ALIGN 16
proxy_ord_118 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_118
    jmp     qword ptr [p_ord_118]
cold_ord_118:
    lea     r11, [p_ord_118]
    jmp     ProxyColdDispatch
proxy_ord_118 ENDP

PUBLIC proxy_ord_119
ALIGN 16
proxy_ord_119 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_119
    jmp     qword ptr [p_ord_119]
cold_ord_119:
    lea     r11, [p_ord_119]
    jmp     ProxyColdDispatch
proxy_ord_119 ENDP

PUBLIC proxy_ord_120
ALIGN 16
proxy_ord_120 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_120
    jmp     qword ptr [p_ord_120]
cold_ord_120:
    lea     r11, [p_ord_120]
    jmp     ProxyColdDispatch
proxy_ord_120 ENDP

PUBLIC proxy_ord_121
ALIGN 16
proxy_ord_121 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_121
    jmp     qword ptr [p_ord_121]
cold_ord_121:
    lea     r11, [p_ord_121]
    jmp     ProxyColdDispatch
proxy_ord_121 ENDP

PUBLIC proxy_ord_122
ALIGN 16
proxy_ord_122 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_122
    jmp     qword ptr [p_ord_122]
cold_ord_122:
    lea     r11, [p_ord_122]
    jmp     ProxyColdDispatch
proxy_ord_122 ENDP

PUBLIC proxy_ord_123
ALIGN 16
proxy_ord_123 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_123
    jmp     qword ptr [p_ord_123]
cold_ord_123:
    lea     r11, [p_ord_123]
    jmp     ProxyColdDispatch
proxy_ord_123 ENDP

PUBLIC proxy_ord_124
ALIGN 16
proxy_ord_124 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_124
    jmp     qword ptr [p_ord_124]
cold_ord_124:
    lea     r11, [p_ord_124]
    jmp     ProxyColdDispatch
proxy_ord_124 ENDP

PUBLIC proxy_ord_125
ALIGN 16
proxy_ord_125 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_125
    jmp     qword ptr [p_ord_125]
cold_ord_125:
    lea     r11, [p_ord_125]
    jmp     ProxyColdDispatch
proxy_ord_125 ENDP

PUBLIC proxy_ord_126
ALIGN 16
proxy_ord_126 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_126
    jmp     qword ptr [p_ord_126]
cold_ord_126:
    lea     r11, [p_ord_126]
    jmp     ProxyColdDispatch
proxy_ord_126 ENDP

PUBLIC proxy_ord_127
ALIGN 16
proxy_ord_127 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_127
    jmp     qword ptr [p_ord_127]
cold_ord_127:
    lea     r11, [p_ord_127]
    jmp     ProxyColdDispatch
proxy_ord_127 ENDP

PUBLIC proxy_ord_128
ALIGN 16
proxy_ord_128 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_128
    jmp     qword ptr [p_ord_128]
cold_ord_128:
    lea     r11, [p_ord_128]
    jmp     ProxyColdDispatch
proxy_ord_128 ENDP

PUBLIC proxy_ord_129
ALIGN 16
proxy_ord_129 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_129
    jmp     qword ptr [p_ord_129]
cold_ord_129:
    lea     r11, [p_ord_129]
    jmp     ProxyColdDispatch
proxy_ord_129 ENDP

PUBLIC proxy_ord_130
ALIGN 16
proxy_ord_130 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_130
    jmp     qword ptr [p_ord_130]
cold_ord_130:
    lea     r11, [p_ord_130]
    jmp     ProxyColdDispatch
proxy_ord_130 ENDP

PUBLIC proxy_ord_131
ALIGN 16
proxy_ord_131 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_131
    jmp     qword ptr [p_ord_131]
cold_ord_131:
    lea     r11, [p_ord_131]
    jmp     ProxyColdDispatch
proxy_ord_131 ENDP

PUBLIC proxy_ord_132
ALIGN 16
proxy_ord_132 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_132
    jmp     qword ptr [p_ord_132]
cold_ord_132:
    lea     r11, [p_ord_132]
    jmp     ProxyColdDispatch
proxy_ord_132 ENDP

PUBLIC proxy_ord_133
ALIGN 16
proxy_ord_133 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_133
    jmp     qword ptr [p_ord_133]
cold_ord_133:
    lea     r11, [p_ord_133]
    jmp     ProxyColdDispatch
proxy_ord_133 ENDP

PUBLIC proxy_ord_134
ALIGN 16
proxy_ord_134 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_134
    jmp     qword ptr [p_ord_134]
cold_ord_134:
    lea     r11, [p_ord_134]
    jmp     ProxyColdDispatch
proxy_ord_134 ENDP

PUBLIC proxy_ord_135
ALIGN 16
proxy_ord_135 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_135
    jmp     qword ptr [p_ord_135]
cold_ord_135:
    lea     r11, [p_ord_135]
    jmp     ProxyColdDispatch
proxy_ord_135 ENDP

PUBLIC proxy_ord_136
ALIGN 16
proxy_ord_136 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_136
    jmp     qword ptr [p_ord_136]
cold_ord_136:
    lea     r11, [p_ord_136]
    jmp     ProxyColdDispatch
proxy_ord_136 ENDP

PUBLIC proxy_ord_137
ALIGN 16
proxy_ord_137 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_137
    jmp     qword ptr [p_ord_137]
cold_ord_137:
    lea     r11, [p_ord_137]
    jmp     ProxyColdDispatch
proxy_ord_137 ENDP

PUBLIC proxy_ord_138
ALIGN 16
proxy_ord_138 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_138
    jmp     qword ptr [p_ord_138]
cold_ord_138:
    lea     r11, [p_ord_138]
    jmp     ProxyColdDispatch
proxy_ord_138 ENDP

PUBLIC proxy_ord_139
ALIGN 16
proxy_ord_139 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_139
    jmp     qword ptr [p_ord_139]
cold_ord_139:
    lea     r11, [p_ord_139]
    jmp     ProxyColdDispatch
proxy_ord_139 ENDP

PUBLIC proxy_ord_140
ALIGN 16
proxy_ord_140 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_140
    jmp     qword ptr [p_ord_140]
cold_ord_140:
    lea     r11, [p_ord_140]
    jmp     ProxyColdDispatch
proxy_ord_140 ENDP

PUBLIC proxy_ord_141
ALIGN 16
proxy_ord_141 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_141
    jmp     qword ptr [p_ord_141]
cold_ord_141:
    lea     r11, [p_ord_141]
    jmp     ProxyColdDispatch
proxy_ord_141 ENDP

PUBLIC proxy_ord_142
ALIGN 16
proxy_ord_142 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_142
    jmp     qword ptr [p_ord_142]
cold_ord_142:
    lea     r11, [p_ord_142]
    jmp     ProxyColdDispatch
proxy_ord_142 ENDP

PUBLIC proxy_ord_143
ALIGN 16
proxy_ord_143 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_143
    jmp     qword ptr [p_ord_143]
cold_ord_143:
    lea     r11, [p_ord_143]
    jmp     ProxyColdDispatch
proxy_ord_143 ENDP

PUBLIC proxy_ord_144
ALIGN 16
proxy_ord_144 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_144
    jmp     qword ptr [p_ord_144]
cold_ord_144:
    lea     r11, [p_ord_144]
    jmp     ProxyColdDispatch
proxy_ord_144 ENDP

PUBLIC proxy_ord_145
ALIGN 16
proxy_ord_145 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_145
    jmp     qword ptr [p_ord_145]
cold_ord_145:
    lea     r11, [p_ord_145]
    jmp     ProxyColdDispatch
proxy_ord_145 ENDP

PUBLIC proxy_ord_146
ALIGN 16
proxy_ord_146 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_146
    jmp     qword ptr [p_ord_146]
cold_ord_146:
    lea     r11, [p_ord_146]
    jmp     ProxyColdDispatch
proxy_ord_146 ENDP

PUBLIC proxy_ord_147
ALIGN 16
proxy_ord_147 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_147
    jmp     qword ptr [p_ord_147]
cold_ord_147:
    lea     r11, [p_ord_147]
    jmp     ProxyColdDispatch
proxy_ord_147 ENDP

PUBLIC proxy_ord_148
ALIGN 16
proxy_ord_148 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_148
    jmp     qword ptr [p_ord_148]
cold_ord_148:
    lea     r11, [p_ord_148]
    jmp     ProxyColdDispatch
proxy_ord_148 ENDP

PUBLIC proxy_ord_149
ALIGN 16
proxy_ord_149 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_149
    jmp     qword ptr [p_ord_149]
cold_ord_149:
    lea     r11, [p_ord_149]
    jmp     ProxyColdDispatch
proxy_ord_149 ENDP

PUBLIC proxy_ord_150
ALIGN 16
proxy_ord_150 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_150
    jmp     qword ptr [p_ord_150]
cold_ord_150:
    lea     r11, [p_ord_150]
    jmp     ProxyColdDispatch
proxy_ord_150 ENDP

PUBLIC proxy_ord_151
ALIGN 16
proxy_ord_151 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_151
    jmp     qword ptr [p_ord_151]
cold_ord_151:
    lea     r11, [p_ord_151]
    jmp     ProxyColdDispatch
proxy_ord_151 ENDP

PUBLIC proxy_ord_152
ALIGN 16
proxy_ord_152 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_152
    jmp     qword ptr [p_ord_152]
cold_ord_152:
    lea     r11, [p_ord_152]
    jmp     ProxyColdDispatch
proxy_ord_152 ENDP

PUBLIC proxy_ord_153
ALIGN 16
proxy_ord_153 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_153
    jmp     qword ptr [p_ord_153]
cold_ord_153:
    lea     r11, [p_ord_153]
    jmp     ProxyColdDispatch
proxy_ord_153 ENDP

PUBLIC proxy_ord_154
ALIGN 16
proxy_ord_154 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_154
    jmp     qword ptr [p_ord_154]
cold_ord_154:
    lea     r11, [p_ord_154]
    jmp     ProxyColdDispatch
proxy_ord_154 ENDP

PUBLIC proxy_ord_155
ALIGN 16
proxy_ord_155 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_155
    jmp     qword ptr [p_ord_155]
cold_ord_155:
    lea     r11, [p_ord_155]
    jmp     ProxyColdDispatch
proxy_ord_155 ENDP

PUBLIC proxy_ord_156
ALIGN 16
proxy_ord_156 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_156
    jmp     qword ptr [p_ord_156]
cold_ord_156:
    lea     r11, [p_ord_156]
    jmp     ProxyColdDispatch
proxy_ord_156 ENDP

PUBLIC proxy_ord_157
ALIGN 16
proxy_ord_157 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_157
    jmp     qword ptr [p_ord_157]
cold_ord_157:
    lea     r11, [p_ord_157]
    jmp     ProxyColdDispatch
proxy_ord_157 ENDP

PUBLIC proxy_ord_158
ALIGN 16
proxy_ord_158 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_158
    jmp     qword ptr [p_ord_158]
cold_ord_158:
    lea     r11, [p_ord_158]
    jmp     ProxyColdDispatch
proxy_ord_158 ENDP

PUBLIC proxy_ord_159
ALIGN 16
proxy_ord_159 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_159
    jmp     qword ptr [p_ord_159]
cold_ord_159:
    lea     r11, [p_ord_159]
    jmp     ProxyColdDispatch
proxy_ord_159 ENDP

PUBLIC proxy_ord_160
ALIGN 16
proxy_ord_160 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_160
    jmp     qword ptr [p_ord_160]
cold_ord_160:
    lea     r11, [p_ord_160]
    jmp     ProxyColdDispatch
proxy_ord_160 ENDP

PUBLIC proxy_ord_161
ALIGN 16
proxy_ord_161 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_161
    jmp     qword ptr [p_ord_161]
cold_ord_161:
    lea     r11, [p_ord_161]
    jmp     ProxyColdDispatch
proxy_ord_161 ENDP

PUBLIC proxy_ord_162
ALIGN 16
proxy_ord_162 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_162
    jmp     qword ptr [p_ord_162]
cold_ord_162:
    lea     r11, [p_ord_162]
    jmp     ProxyColdDispatch
proxy_ord_162 ENDP

PUBLIC proxy_ord_163
ALIGN 16
proxy_ord_163 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_163
    jmp     qword ptr [p_ord_163]
cold_ord_163:
    lea     r11, [p_ord_163]
    jmp     ProxyColdDispatch
proxy_ord_163 ENDP

PUBLIC proxy_ord_164
ALIGN 16
proxy_ord_164 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_164
    jmp     qword ptr [p_ord_164]
cold_ord_164:
    lea     r11, [p_ord_164]
    jmp     ProxyColdDispatch
proxy_ord_164 ENDP

PUBLIC proxy_ord_165
ALIGN 16
proxy_ord_165 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_165
    jmp     qword ptr [p_ord_165]
cold_ord_165:
    lea     r11, [p_ord_165]
    jmp     ProxyColdDispatch
proxy_ord_165 ENDP

PUBLIC proxy_ord_166
ALIGN 16
proxy_ord_166 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_166
    jmp     qword ptr [p_ord_166]
cold_ord_166:
    lea     r11, [p_ord_166]
    jmp     ProxyColdDispatch
proxy_ord_166 ENDP

PUBLIC proxy_ord_167
ALIGN 16
proxy_ord_167 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_167
    jmp     qword ptr [p_ord_167]
cold_ord_167:
    lea     r11, [p_ord_167]
    jmp     ProxyColdDispatch
proxy_ord_167 ENDP

PUBLIC proxy_ord_168
ALIGN 16
proxy_ord_168 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_168
    jmp     qword ptr [p_ord_168]
cold_ord_168:
    lea     r11, [p_ord_168]
    jmp     ProxyColdDispatch
proxy_ord_168 ENDP

PUBLIC proxy_ord_169
ALIGN 16
proxy_ord_169 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_169
    jmp     qword ptr [p_ord_169]
cold_ord_169:
    lea     r11, [p_ord_169]
    jmp     ProxyColdDispatch
proxy_ord_169 ENDP

PUBLIC proxy_ord_170
ALIGN 16
proxy_ord_170 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_170
    jmp     qword ptr [p_ord_170]
cold_ord_170:
    lea     r11, [p_ord_170]
    jmp     ProxyColdDispatch
proxy_ord_170 ENDP

PUBLIC proxy_ord_171
ALIGN 16
proxy_ord_171 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_171
    jmp     qword ptr [p_ord_171]
cold_ord_171:
    lea     r11, [p_ord_171]
    jmp     ProxyColdDispatch
proxy_ord_171 ENDP

PUBLIC proxy_ord_172
ALIGN 16
proxy_ord_172 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_172
    jmp     qword ptr [p_ord_172]
cold_ord_172:
    lea     r11, [p_ord_172]
    jmp     ProxyColdDispatch
proxy_ord_172 ENDP

PUBLIC proxy_ord_173
ALIGN 16
proxy_ord_173 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_173
    jmp     qword ptr [p_ord_173]
cold_ord_173:
    lea     r11, [p_ord_173]
    jmp     ProxyColdDispatch
proxy_ord_173 ENDP

PUBLIC proxy_ord_174
ALIGN 16
proxy_ord_174 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_174
    jmp     qword ptr [p_ord_174]
cold_ord_174:
    lea     r11, [p_ord_174]
    jmp     ProxyColdDispatch
proxy_ord_174 ENDP

PUBLIC proxy_ord_175
ALIGN 16
proxy_ord_175 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_175
    jmp     qword ptr [p_ord_175]
cold_ord_175:
    lea     r11, [p_ord_175]
    jmp     ProxyColdDispatch
proxy_ord_175 ENDP

PUBLIC proxy_ord_176
ALIGN 16
proxy_ord_176 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_176
    jmp     qword ptr [p_ord_176]
cold_ord_176:
    lea     r11, [p_ord_176]
    jmp     ProxyColdDispatch
proxy_ord_176 ENDP

PUBLIC proxy_ord_177
ALIGN 16
proxy_ord_177 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_177
    jmp     qword ptr [p_ord_177]
cold_ord_177:
    lea     r11, [p_ord_177]
    jmp     ProxyColdDispatch
proxy_ord_177 ENDP

PUBLIC proxy_ord_178
ALIGN 16
proxy_ord_178 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_178
    jmp     qword ptr [p_ord_178]
cold_ord_178:
    lea     r11, [p_ord_178]
    jmp     ProxyColdDispatch
proxy_ord_178 ENDP

PUBLIC proxy_ord_179
ALIGN 16
proxy_ord_179 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_179
    jmp     qword ptr [p_ord_179]
cold_ord_179:
    lea     r11, [p_ord_179]
    jmp     ProxyColdDispatch
proxy_ord_179 ENDP

PUBLIC proxy_ord_180
ALIGN 16
proxy_ord_180 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_180
    jmp     qword ptr [p_ord_180]
cold_ord_180:
    lea     r11, [p_ord_180]
    jmp     ProxyColdDispatch
proxy_ord_180 ENDP

PUBLIC proxy_ord_181
ALIGN 16
proxy_ord_181 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_181
    jmp     qword ptr [p_ord_181]
cold_ord_181:
    lea     r11, [p_ord_181]
    jmp     ProxyColdDispatch
proxy_ord_181 ENDP

PUBLIC proxy_ord_182
ALIGN 16
proxy_ord_182 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_182
    jmp     qword ptr [p_ord_182]
cold_ord_182:
    lea     r11, [p_ord_182]
    jmp     ProxyColdDispatch
proxy_ord_182 ENDP

PUBLIC proxy_ord_183
ALIGN 16
proxy_ord_183 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_183
    jmp     qword ptr [p_ord_183]
cold_ord_183:
    lea     r11, [p_ord_183]
    jmp     ProxyColdDispatch
proxy_ord_183 ENDP

PUBLIC proxy_ord_184
ALIGN 16
proxy_ord_184 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_184
    jmp     qword ptr [p_ord_184]
cold_ord_184:
    lea     r11, [p_ord_184]
    jmp     ProxyColdDispatch
proxy_ord_184 ENDP

PUBLIC proxy_ord_185
ALIGN 16
proxy_ord_185 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_185
    jmp     qword ptr [p_ord_185]
cold_ord_185:
    lea     r11, [p_ord_185]
    jmp     ProxyColdDispatch
proxy_ord_185 ENDP

PUBLIC proxy_ord_186
ALIGN 16
proxy_ord_186 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_186
    jmp     qword ptr [p_ord_186]
cold_ord_186:
    lea     r11, [p_ord_186]
    jmp     ProxyColdDispatch
proxy_ord_186 ENDP

PUBLIC proxy_ord_187
ALIGN 16
proxy_ord_187 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_187
    jmp     qword ptr [p_ord_187]
cold_ord_187:
    lea     r11, [p_ord_187]
    jmp     ProxyColdDispatch
proxy_ord_187 ENDP

PUBLIC proxy_ord_188
ALIGN 16
proxy_ord_188 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_188
    jmp     qword ptr [p_ord_188]
cold_ord_188:
    lea     r11, [p_ord_188]
    jmp     ProxyColdDispatch
proxy_ord_188 ENDP

PUBLIC proxy_ord_189
ALIGN 16
proxy_ord_189 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_189
    jmp     qword ptr [p_ord_189]
cold_ord_189:
    lea     r11, [p_ord_189]
    jmp     ProxyColdDispatch
proxy_ord_189 ENDP

PUBLIC proxy_ord_190
ALIGN 16
proxy_ord_190 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_190
    jmp     qword ptr [p_ord_190]
cold_ord_190:
    lea     r11, [p_ord_190]
    jmp     ProxyColdDispatch
proxy_ord_190 ENDP

PUBLIC proxy_ord_191
ALIGN 16
proxy_ord_191 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_191
    jmp     qword ptr [p_ord_191]
cold_ord_191:
    lea     r11, [p_ord_191]
    jmp     ProxyColdDispatch
proxy_ord_191 ENDP

PUBLIC proxy_ord_192
ALIGN 16
proxy_ord_192 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_192
    jmp     qword ptr [p_ord_192]
cold_ord_192:
    lea     r11, [p_ord_192]
    jmp     ProxyColdDispatch
proxy_ord_192 ENDP

PUBLIC proxy_ord_193
ALIGN 16
proxy_ord_193 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_193
    jmp     qword ptr [p_ord_193]
cold_ord_193:
    lea     r11, [p_ord_193]
    jmp     ProxyColdDispatch
proxy_ord_193 ENDP

PUBLIC proxy_ord_194
ALIGN 16
proxy_ord_194 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_194
    jmp     qword ptr [p_ord_194]
cold_ord_194:
    lea     r11, [p_ord_194]
    jmp     ProxyColdDispatch
proxy_ord_194 ENDP

PUBLIC proxy_ord_195
ALIGN 16
proxy_ord_195 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_195
    jmp     qword ptr [p_ord_195]
cold_ord_195:
    lea     r11, [p_ord_195]
    jmp     ProxyColdDispatch
proxy_ord_195 ENDP

PUBLIC proxy_ord_196
ALIGN 16
proxy_ord_196 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_196
    jmp     qword ptr [p_ord_196]
cold_ord_196:
    lea     r11, [p_ord_196]
    jmp     ProxyColdDispatch
proxy_ord_196 ENDP

PUBLIC proxy_ord_197
ALIGN 16
proxy_ord_197 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_197
    jmp     qword ptr [p_ord_197]
cold_ord_197:
    lea     r11, [p_ord_197]
    jmp     ProxyColdDispatch
proxy_ord_197 ENDP

PUBLIC proxy_ord_198
ALIGN 16
proxy_ord_198 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_198
    jmp     qword ptr [p_ord_198]
cold_ord_198:
    lea     r11, [p_ord_198]
    jmp     ProxyColdDispatch
proxy_ord_198 ENDP

PUBLIC proxy_ord_199
ALIGN 16
proxy_ord_199 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_199
    jmp     qword ptr [p_ord_199]
cold_ord_199:
    lea     r11, [p_ord_199]
    jmp     ProxyColdDispatch
proxy_ord_199 ENDP

PUBLIC proxy_ord_200
ALIGN 16
proxy_ord_200 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_200
    jmp     qword ptr [p_ord_200]
cold_ord_200:
    lea     r11, [p_ord_200]
    jmp     ProxyColdDispatch
proxy_ord_200 ENDP

PUBLIC proxy_ord_201
ALIGN 16
proxy_ord_201 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_201
    jmp     qword ptr [p_ord_201]
cold_ord_201:
    lea     r11, [p_ord_201]
    jmp     ProxyColdDispatch
proxy_ord_201 ENDP

PUBLIC proxy_ord_202
ALIGN 16
proxy_ord_202 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_202
    jmp     qword ptr [p_ord_202]
cold_ord_202:
    lea     r11, [p_ord_202]
    jmp     ProxyColdDispatch
proxy_ord_202 ENDP

PUBLIC proxy_ord_203
ALIGN 16
proxy_ord_203 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_203
    jmp     qword ptr [p_ord_203]
cold_ord_203:
    lea     r11, [p_ord_203]
    jmp     ProxyColdDispatch
proxy_ord_203 ENDP

PUBLIC proxy_ord_204
ALIGN 16
proxy_ord_204 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_204
    jmp     qword ptr [p_ord_204]
cold_ord_204:
    lea     r11, [p_ord_204]
    jmp     ProxyColdDispatch
proxy_ord_204 ENDP

PUBLIC proxy_ord_205
ALIGN 16
proxy_ord_205 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_205
    jmp     qword ptr [p_ord_205]
cold_ord_205:
    lea     r11, [p_ord_205]
    jmp     ProxyColdDispatch
proxy_ord_205 ENDP

PUBLIC proxy_ord_206
ALIGN 16
proxy_ord_206 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_206
    jmp     qword ptr [p_ord_206]
cold_ord_206:
    lea     r11, [p_ord_206]
    jmp     ProxyColdDispatch
proxy_ord_206 ENDP

PUBLIC proxy_ord_207
ALIGN 16
proxy_ord_207 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_207
    jmp     qword ptr [p_ord_207]
cold_ord_207:
    lea     r11, [p_ord_207]
    jmp     ProxyColdDispatch
proxy_ord_207 ENDP

PUBLIC proxy_ord_208
ALIGN 16
proxy_ord_208 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_208
    jmp     qword ptr [p_ord_208]
cold_ord_208:
    lea     r11, [p_ord_208]
    jmp     ProxyColdDispatch
proxy_ord_208 ENDP

PUBLIC proxy_ord_209
ALIGN 16
proxy_ord_209 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_209
    jmp     qword ptr [p_ord_209]
cold_ord_209:
    lea     r11, [p_ord_209]
    jmp     ProxyColdDispatch
proxy_ord_209 ENDP

PUBLIC proxy_ord_210
ALIGN 16
proxy_ord_210 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_210
    jmp     qword ptr [p_ord_210]
cold_ord_210:
    lea     r11, [p_ord_210]
    jmp     ProxyColdDispatch
proxy_ord_210 ENDP

PUBLIC proxy_ord_211
ALIGN 16
proxy_ord_211 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_211
    jmp     qword ptr [p_ord_211]
cold_ord_211:
    lea     r11, [p_ord_211]
    jmp     ProxyColdDispatch
proxy_ord_211 ENDP

PUBLIC proxy_ord_212
ALIGN 16
proxy_ord_212 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_212
    jmp     qword ptr [p_ord_212]
cold_ord_212:
    lea     r11, [p_ord_212]
    jmp     ProxyColdDispatch
proxy_ord_212 ENDP

PUBLIC proxy_ord_213
ALIGN 16
proxy_ord_213 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_213
    jmp     qword ptr [p_ord_213]
cold_ord_213:
    lea     r11, [p_ord_213]
    jmp     ProxyColdDispatch
proxy_ord_213 ENDP

PUBLIC proxy_ord_214
ALIGN 16
proxy_ord_214 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_214
    jmp     qword ptr [p_ord_214]
cold_ord_214:
    lea     r11, [p_ord_214]
    jmp     ProxyColdDispatch
proxy_ord_214 ENDP

PUBLIC proxy_ord_215
ALIGN 16
proxy_ord_215 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_215
    jmp     qword ptr [p_ord_215]
cold_ord_215:
    lea     r11, [p_ord_215]
    jmp     ProxyColdDispatch
proxy_ord_215 ENDP

PUBLIC proxy_ord_216
ALIGN 16
proxy_ord_216 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_216
    jmp     qword ptr [p_ord_216]
cold_ord_216:
    lea     r11, [p_ord_216]
    jmp     ProxyColdDispatch
proxy_ord_216 ENDP

PUBLIC proxy_ord_217
ALIGN 16
proxy_ord_217 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_217
    jmp     qword ptr [p_ord_217]
cold_ord_217:
    lea     r11, [p_ord_217]
    jmp     ProxyColdDispatch
proxy_ord_217 ENDP

PUBLIC proxy_ord_218
ALIGN 16
proxy_ord_218 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_218
    jmp     qword ptr [p_ord_218]
cold_ord_218:
    lea     r11, [p_ord_218]
    jmp     ProxyColdDispatch
proxy_ord_218 ENDP

PUBLIC proxy_ord_219
ALIGN 16
proxy_ord_219 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_219
    jmp     qword ptr [p_ord_219]
cold_ord_219:
    lea     r11, [p_ord_219]
    jmp     ProxyColdDispatch
proxy_ord_219 ENDP

PUBLIC proxy_ord_220
ALIGN 16
proxy_ord_220 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_220
    jmp     qword ptr [p_ord_220]
cold_ord_220:
    lea     r11, [p_ord_220]
    jmp     ProxyColdDispatch
proxy_ord_220 ENDP

PUBLIC proxy_ord_221
ALIGN 16
proxy_ord_221 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_221
    jmp     qword ptr [p_ord_221]
cold_ord_221:
    lea     r11, [p_ord_221]
    jmp     ProxyColdDispatch
proxy_ord_221 ENDP

PUBLIC proxy_ord_222
ALIGN 16
proxy_ord_222 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_222
    jmp     qword ptr [p_ord_222]
cold_ord_222:
    lea     r11, [p_ord_222]
    jmp     ProxyColdDispatch
proxy_ord_222 ENDP

PUBLIC proxy_ord_223
ALIGN 16
proxy_ord_223 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_223
    jmp     qword ptr [p_ord_223]
cold_ord_223:
    lea     r11, [p_ord_223]
    jmp     ProxyColdDispatch
proxy_ord_223 ENDP

PUBLIC proxy_ord_224
ALIGN 16
proxy_ord_224 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_224
    jmp     qword ptr [p_ord_224]
cold_ord_224:
    lea     r11, [p_ord_224]
    jmp     ProxyColdDispatch
proxy_ord_224 ENDP

PUBLIC proxy_ord_225
ALIGN 16
proxy_ord_225 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_225
    jmp     qword ptr [p_ord_225]
cold_ord_225:
    lea     r11, [p_ord_225]
    jmp     ProxyColdDispatch
proxy_ord_225 ENDP

PUBLIC proxy_ord_226
ALIGN 16
proxy_ord_226 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_226
    jmp     qword ptr [p_ord_226]
cold_ord_226:
    lea     r11, [p_ord_226]
    jmp     ProxyColdDispatch
proxy_ord_226 ENDP

PUBLIC proxy_ord_227
ALIGN 16
proxy_ord_227 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_227
    jmp     qword ptr [p_ord_227]
cold_ord_227:
    lea     r11, [p_ord_227]
    jmp     ProxyColdDispatch
proxy_ord_227 ENDP

PUBLIC proxy_ord_228
ALIGN 16
proxy_ord_228 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_228
    jmp     qword ptr [p_ord_228]
cold_ord_228:
    lea     r11, [p_ord_228]
    jmp     ProxyColdDispatch
proxy_ord_228 ENDP

PUBLIC proxy_ord_229
ALIGN 16
proxy_ord_229 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_229
    jmp     qword ptr [p_ord_229]
cold_ord_229:
    lea     r11, [p_ord_229]
    jmp     ProxyColdDispatch
proxy_ord_229 ENDP

PUBLIC proxy_ord_230
ALIGN 16
proxy_ord_230 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_230
    jmp     qword ptr [p_ord_230]
cold_ord_230:
    lea     r11, [p_ord_230]
    jmp     ProxyColdDispatch
proxy_ord_230 ENDP

PUBLIC proxy_ord_231
ALIGN 16
proxy_ord_231 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_231
    jmp     qword ptr [p_ord_231]
cold_ord_231:
    lea     r11, [p_ord_231]
    jmp     ProxyColdDispatch
proxy_ord_231 ENDP

PUBLIC proxy_ord_232
ALIGN 16
proxy_ord_232 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_232
    jmp     qword ptr [p_ord_232]
cold_ord_232:
    lea     r11, [p_ord_232]
    jmp     ProxyColdDispatch
proxy_ord_232 ENDP

PUBLIC proxy_ord_233
ALIGN 16
proxy_ord_233 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_233
    jmp     qword ptr [p_ord_233]
cold_ord_233:
    lea     r11, [p_ord_233]
    jmp     ProxyColdDispatch
proxy_ord_233 ENDP

PUBLIC proxy_ord_234
ALIGN 16
proxy_ord_234 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_234
    jmp     qword ptr [p_ord_234]
cold_ord_234:
    lea     r11, [p_ord_234]
    jmp     ProxyColdDispatch
proxy_ord_234 ENDP

PUBLIC proxy_ord_235
ALIGN 16
proxy_ord_235 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_235
    jmp     qword ptr [p_ord_235]
cold_ord_235:
    lea     r11, [p_ord_235]
    jmp     ProxyColdDispatch
proxy_ord_235 ENDP

PUBLIC proxy_ord_236
ALIGN 16
proxy_ord_236 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_236
    jmp     qword ptr [p_ord_236]
cold_ord_236:
    lea     r11, [p_ord_236]
    jmp     ProxyColdDispatch
proxy_ord_236 ENDP

PUBLIC proxy_ord_237
ALIGN 16
proxy_ord_237 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_237
    jmp     qword ptr [p_ord_237]
cold_ord_237:
    lea     r11, [p_ord_237]
    jmp     ProxyColdDispatch
proxy_ord_237 ENDP

PUBLIC proxy_ord_238
ALIGN 16
proxy_ord_238 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_238
    jmp     qword ptr [p_ord_238]
cold_ord_238:
    lea     r11, [p_ord_238]
    jmp     ProxyColdDispatch
proxy_ord_238 ENDP

PUBLIC proxy_ord_239
ALIGN 16
proxy_ord_239 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_239
    jmp     qword ptr [p_ord_239]
cold_ord_239:
    lea     r11, [p_ord_239]
    jmp     ProxyColdDispatch
proxy_ord_239 ENDP

PUBLIC proxy_ord_240
ALIGN 16
proxy_ord_240 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_240
    jmp     qword ptr [p_ord_240]
cold_ord_240:
    lea     r11, [p_ord_240]
    jmp     ProxyColdDispatch
proxy_ord_240 ENDP

PUBLIC proxy_ord_241
ALIGN 16
proxy_ord_241 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_241
    jmp     qword ptr [p_ord_241]
cold_ord_241:
    lea     r11, [p_ord_241]
    jmp     ProxyColdDispatch
proxy_ord_241 ENDP

PUBLIC proxy_ord_242
ALIGN 16
proxy_ord_242 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_242
    jmp     qword ptr [p_ord_242]
cold_ord_242:
    lea     r11, [p_ord_242]
    jmp     ProxyColdDispatch
proxy_ord_242 ENDP

PUBLIC proxy_ord_243
ALIGN 16
proxy_ord_243 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_243
    jmp     qword ptr [p_ord_243]
cold_ord_243:
    lea     r11, [p_ord_243]
    jmp     ProxyColdDispatch
proxy_ord_243 ENDP

PUBLIC proxy_ord_244
ALIGN 16
proxy_ord_244 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_244
    jmp     qword ptr [p_ord_244]
cold_ord_244:
    lea     r11, [p_ord_244]
    jmp     ProxyColdDispatch
proxy_ord_244 ENDP

PUBLIC proxy_ord_245
ALIGN 16
proxy_ord_245 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_245
    jmp     qword ptr [p_ord_245]
cold_ord_245:
    lea     r11, [p_ord_245]
    jmp     ProxyColdDispatch
proxy_ord_245 ENDP

PUBLIC proxy_ord_246
ALIGN 16
proxy_ord_246 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_246
    jmp     qword ptr [p_ord_246]
cold_ord_246:
    lea     r11, [p_ord_246]
    jmp     ProxyColdDispatch
proxy_ord_246 ENDP

PUBLIC proxy_ord_247
ALIGN 16
proxy_ord_247 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_247
    jmp     qword ptr [p_ord_247]
cold_ord_247:
    lea     r11, [p_ord_247]
    jmp     ProxyColdDispatch
proxy_ord_247 ENDP

PUBLIC proxy_ord_248
ALIGN 16
proxy_ord_248 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_248
    jmp     qword ptr [p_ord_248]
cold_ord_248:
    lea     r11, [p_ord_248]
    jmp     ProxyColdDispatch
proxy_ord_248 ENDP

PUBLIC proxy_ord_249
ALIGN 16
proxy_ord_249 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_249
    jmp     qword ptr [p_ord_249]
cold_ord_249:
    lea     r11, [p_ord_249]
    jmp     ProxyColdDispatch
proxy_ord_249 ENDP

PUBLIC proxy_ord_250
ALIGN 16
proxy_ord_250 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_250
    jmp     qword ptr [p_ord_250]
cold_ord_250:
    lea     r11, [p_ord_250]
    jmp     ProxyColdDispatch
proxy_ord_250 ENDP

PUBLIC proxy_ord_251
ALIGN 16
proxy_ord_251 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_251
    jmp     qword ptr [p_ord_251]
cold_ord_251:
    lea     r11, [p_ord_251]
    jmp     ProxyColdDispatch
proxy_ord_251 ENDP

PUBLIC proxy_ord_252
ALIGN 16
proxy_ord_252 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_252
    jmp     qword ptr [p_ord_252]
cold_ord_252:
    lea     r11, [p_ord_252]
    jmp     ProxyColdDispatch
proxy_ord_252 ENDP

PUBLIC proxy_ord_253
ALIGN 16
proxy_ord_253 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_253
    jmp     qword ptr [p_ord_253]
cold_ord_253:
    lea     r11, [p_ord_253]
    jmp     ProxyColdDispatch
proxy_ord_253 ENDP

PUBLIC proxy_ord_254
ALIGN 16
proxy_ord_254 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_254
    jmp     qword ptr [p_ord_254]
cold_ord_254:
    lea     r11, [p_ord_254]
    jmp     ProxyColdDispatch
proxy_ord_254 ENDP

PUBLIC proxy_ord_255
ALIGN 16
proxy_ord_255 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_255
    jmp     qword ptr [p_ord_255]
cold_ord_255:
    lea     r11, [p_ord_255]
    jmp     ProxyColdDispatch
proxy_ord_255 ENDP

PUBLIC proxy_ord_256
ALIGN 16
proxy_ord_256 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_256
    jmp     qword ptr [p_ord_256]
cold_ord_256:
    lea     r11, [p_ord_256]
    jmp     ProxyColdDispatch
proxy_ord_256 ENDP

PUBLIC proxy_ord_257
ALIGN 16
proxy_ord_257 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_257
    jmp     qword ptr [p_ord_257]
cold_ord_257:
    lea     r11, [p_ord_257]
    jmp     ProxyColdDispatch
proxy_ord_257 ENDP

PUBLIC proxy_ord_258
ALIGN 16
proxy_ord_258 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_258
    jmp     qword ptr [p_ord_258]
cold_ord_258:
    lea     r11, [p_ord_258]
    jmp     ProxyColdDispatch
proxy_ord_258 ENDP

PUBLIC proxy_ord_259
ALIGN 16
proxy_ord_259 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_259
    jmp     qword ptr [p_ord_259]
cold_ord_259:
    lea     r11, [p_ord_259]
    jmp     ProxyColdDispatch
proxy_ord_259 ENDP

PUBLIC proxy_ord_260
ALIGN 16
proxy_ord_260 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_260
    jmp     qword ptr [p_ord_260]
cold_ord_260:
    lea     r11, [p_ord_260]
    jmp     ProxyColdDispatch
proxy_ord_260 ENDP

PUBLIC proxy_ord_261
ALIGN 16
proxy_ord_261 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_261
    jmp     qword ptr [p_ord_261]
cold_ord_261:
    lea     r11, [p_ord_261]
    jmp     ProxyColdDispatch
proxy_ord_261 ENDP

PUBLIC proxy_ord_262
ALIGN 16
proxy_ord_262 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_262
    jmp     qword ptr [p_ord_262]
cold_ord_262:
    lea     r11, [p_ord_262]
    jmp     ProxyColdDispatch
proxy_ord_262 ENDP

PUBLIC proxy_ord_263
ALIGN 16
proxy_ord_263 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_263
    jmp     qword ptr [p_ord_263]
cold_ord_263:
    lea     r11, [p_ord_263]
    jmp     ProxyColdDispatch
proxy_ord_263 ENDP

PUBLIC proxy_ord_264
ALIGN 16
proxy_ord_264 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_264
    jmp     qword ptr [p_ord_264]
cold_ord_264:
    lea     r11, [p_ord_264]
    jmp     ProxyColdDispatch
proxy_ord_264 ENDP

PUBLIC proxy_ord_265
ALIGN 16
proxy_ord_265 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_265
    jmp     qword ptr [p_ord_265]
cold_ord_265:
    lea     r11, [p_ord_265]
    jmp     ProxyColdDispatch
proxy_ord_265 ENDP

PUBLIC proxy_ord_266
ALIGN 16
proxy_ord_266 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_266
    jmp     qword ptr [p_ord_266]
cold_ord_266:
    lea     r11, [p_ord_266]
    jmp     ProxyColdDispatch
proxy_ord_266 ENDP

PUBLIC proxy_ord_267
ALIGN 16
proxy_ord_267 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_267
    jmp     qword ptr [p_ord_267]
cold_ord_267:
    lea     r11, [p_ord_267]
    jmp     ProxyColdDispatch
proxy_ord_267 ENDP

PUBLIC proxy_ord_268
ALIGN 16
proxy_ord_268 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_268
    jmp     qword ptr [p_ord_268]
cold_ord_268:
    lea     r11, [p_ord_268]
    jmp     ProxyColdDispatch
proxy_ord_268 ENDP

PUBLIC proxy_ord_269
ALIGN 16
proxy_ord_269 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_269
    jmp     qword ptr [p_ord_269]
cold_ord_269:
    lea     r11, [p_ord_269]
    jmp     ProxyColdDispatch
proxy_ord_269 ENDP

PUBLIC proxy_ord_270
ALIGN 16
proxy_ord_270 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_270
    jmp     qword ptr [p_ord_270]
cold_ord_270:
    lea     r11, [p_ord_270]
    jmp     ProxyColdDispatch
proxy_ord_270 ENDP

PUBLIC proxy_ord_271
ALIGN 16
proxy_ord_271 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_271
    jmp     qword ptr [p_ord_271]
cold_ord_271:
    lea     r11, [p_ord_271]
    jmp     ProxyColdDispatch
proxy_ord_271 ENDP

PUBLIC proxy_ord_272
ALIGN 16
proxy_ord_272 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_272
    jmp     qword ptr [p_ord_272]
cold_ord_272:
    lea     r11, [p_ord_272]
    jmp     ProxyColdDispatch
proxy_ord_272 ENDP

PUBLIC proxy_ord_273
ALIGN 16
proxy_ord_273 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_273
    jmp     qword ptr [p_ord_273]
cold_ord_273:
    lea     r11, [p_ord_273]
    jmp     ProxyColdDispatch
proxy_ord_273 ENDP

PUBLIC proxy_ord_274
ALIGN 16
proxy_ord_274 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_274
    jmp     qword ptr [p_ord_274]
cold_ord_274:
    lea     r11, [p_ord_274]
    jmp     ProxyColdDispatch
proxy_ord_274 ENDP

PUBLIC proxy_ord_275
ALIGN 16
proxy_ord_275 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_275
    jmp     qword ptr [p_ord_275]
cold_ord_275:
    lea     r11, [p_ord_275]
    jmp     ProxyColdDispatch
proxy_ord_275 ENDP

PUBLIC proxy_ord_276
ALIGN 16
proxy_ord_276 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_276
    jmp     qword ptr [p_ord_276]
cold_ord_276:
    lea     r11, [p_ord_276]
    jmp     ProxyColdDispatch
proxy_ord_276 ENDP

PUBLIC proxy_ord_277
ALIGN 16
proxy_ord_277 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_277
    jmp     qword ptr [p_ord_277]
cold_ord_277:
    lea     r11, [p_ord_277]
    jmp     ProxyColdDispatch
proxy_ord_277 ENDP

PUBLIC proxy_ord_278
ALIGN 16
proxy_ord_278 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_278
    jmp     qword ptr [p_ord_278]
cold_ord_278:
    lea     r11, [p_ord_278]
    jmp     ProxyColdDispatch
proxy_ord_278 ENDP

PUBLIC proxy_ord_279
ALIGN 16
proxy_ord_279 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_279
    jmp     qword ptr [p_ord_279]
cold_ord_279:
    lea     r11, [p_ord_279]
    jmp     ProxyColdDispatch
proxy_ord_279 ENDP

PUBLIC proxy_ord_280
ALIGN 16
proxy_ord_280 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_280
    jmp     qword ptr [p_ord_280]
cold_ord_280:
    lea     r11, [p_ord_280]
    jmp     ProxyColdDispatch
proxy_ord_280 ENDP

PUBLIC proxy_ord_281
ALIGN 16
proxy_ord_281 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_281
    jmp     qword ptr [p_ord_281]
cold_ord_281:
    lea     r11, [p_ord_281]
    jmp     ProxyColdDispatch
proxy_ord_281 ENDP

PUBLIC proxy_ord_282
ALIGN 16
proxy_ord_282 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_282
    jmp     qword ptr [p_ord_282]
cold_ord_282:
    lea     r11, [p_ord_282]
    jmp     ProxyColdDispatch
proxy_ord_282 ENDP

PUBLIC proxy_ord_283
ALIGN 16
proxy_ord_283 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_283
    jmp     qword ptr [p_ord_283]
cold_ord_283:
    lea     r11, [p_ord_283]
    jmp     ProxyColdDispatch
proxy_ord_283 ENDP

PUBLIC proxy_ord_284
ALIGN 16
proxy_ord_284 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_284
    jmp     qword ptr [p_ord_284]
cold_ord_284:
    lea     r11, [p_ord_284]
    jmp     ProxyColdDispatch
proxy_ord_284 ENDP

PUBLIC proxy_ord_285
ALIGN 16
proxy_ord_285 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_285
    jmp     qword ptr [p_ord_285]
cold_ord_285:
    lea     r11, [p_ord_285]
    jmp     ProxyColdDispatch
proxy_ord_285 ENDP

PUBLIC proxy_ord_286
ALIGN 16
proxy_ord_286 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_286
    jmp     qword ptr [p_ord_286]
cold_ord_286:
    lea     r11, [p_ord_286]
    jmp     ProxyColdDispatch
proxy_ord_286 ENDP

PUBLIC proxy_ord_287
ALIGN 16
proxy_ord_287 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_287
    jmp     qword ptr [p_ord_287]
cold_ord_287:
    lea     r11, [p_ord_287]
    jmp     ProxyColdDispatch
proxy_ord_287 ENDP

PUBLIC proxy_ord_288
ALIGN 16
proxy_ord_288 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_288
    jmp     qword ptr [p_ord_288]
cold_ord_288:
    lea     r11, [p_ord_288]
    jmp     ProxyColdDispatch
proxy_ord_288 ENDP

PUBLIC proxy_ord_289
ALIGN 16
proxy_ord_289 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_289
    jmp     qword ptr [p_ord_289]
cold_ord_289:
    lea     r11, [p_ord_289]
    jmp     ProxyColdDispatch
proxy_ord_289 ENDP

PUBLIC proxy_ord_290
ALIGN 16
proxy_ord_290 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_290
    jmp     qword ptr [p_ord_290]
cold_ord_290:
    lea     r11, [p_ord_290]
    jmp     ProxyColdDispatch
proxy_ord_290 ENDP

PUBLIC proxy_ord_291
ALIGN 16
proxy_ord_291 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_291
    jmp     qword ptr [p_ord_291]
cold_ord_291:
    lea     r11, [p_ord_291]
    jmp     ProxyColdDispatch
proxy_ord_291 ENDP

PUBLIC proxy_ord_292
ALIGN 16
proxy_ord_292 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_292
    jmp     qword ptr [p_ord_292]
cold_ord_292:
    lea     r11, [p_ord_292]
    jmp     ProxyColdDispatch
proxy_ord_292 ENDP

PUBLIC proxy_ord_293
ALIGN 16
proxy_ord_293 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_293
    jmp     qword ptr [p_ord_293]
cold_ord_293:
    lea     r11, [p_ord_293]
    jmp     ProxyColdDispatch
proxy_ord_293 ENDP

PUBLIC proxy_ord_294
ALIGN 16
proxy_ord_294 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_294
    jmp     qword ptr [p_ord_294]
cold_ord_294:
    lea     r11, [p_ord_294]
    jmp     ProxyColdDispatch
proxy_ord_294 ENDP

PUBLIC proxy_ord_295
ALIGN 16
proxy_ord_295 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_295
    jmp     qword ptr [p_ord_295]
cold_ord_295:
    lea     r11, [p_ord_295]
    jmp     ProxyColdDispatch
proxy_ord_295 ENDP

PUBLIC proxy_ord_296
ALIGN 16
proxy_ord_296 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_296
    jmp     qword ptr [p_ord_296]
cold_ord_296:
    lea     r11, [p_ord_296]
    jmp     ProxyColdDispatch
proxy_ord_296 ENDP

PUBLIC proxy_ord_297
ALIGN 16
proxy_ord_297 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_297
    jmp     qword ptr [p_ord_297]
cold_ord_297:
    lea     r11, [p_ord_297]
    jmp     ProxyColdDispatch
proxy_ord_297 ENDP

PUBLIC proxy_ord_298
ALIGN 16
proxy_ord_298 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_298
    jmp     qword ptr [p_ord_298]
cold_ord_298:
    lea     r11, [p_ord_298]
    jmp     ProxyColdDispatch
proxy_ord_298 ENDP

PUBLIC proxy_ord_299
ALIGN 16
proxy_ord_299 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_299
    jmp     qword ptr [p_ord_299]
cold_ord_299:
    lea     r11, [p_ord_299]
    jmp     ProxyColdDispatch
proxy_ord_299 ENDP

PUBLIC proxy_ord_300
ALIGN 16
proxy_ord_300 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_300
    jmp     qword ptr [p_ord_300]
cold_ord_300:
    lea     r11, [p_ord_300]
    jmp     ProxyColdDispatch
proxy_ord_300 ENDP

PUBLIC proxy_ord_301
ALIGN 16
proxy_ord_301 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_301
    jmp     qword ptr [p_ord_301]
cold_ord_301:
    lea     r11, [p_ord_301]
    jmp     ProxyColdDispatch
proxy_ord_301 ENDP

PUBLIC proxy_ord_302
ALIGN 16
proxy_ord_302 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_302
    jmp     qword ptr [p_ord_302]
cold_ord_302:
    lea     r11, [p_ord_302]
    jmp     ProxyColdDispatch
proxy_ord_302 ENDP

PUBLIC proxy_ord_303
ALIGN 16
proxy_ord_303 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_303
    jmp     qword ptr [p_ord_303]
cold_ord_303:
    lea     r11, [p_ord_303]
    jmp     ProxyColdDispatch
proxy_ord_303 ENDP

PUBLIC proxy_ord_304
ALIGN 16
proxy_ord_304 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_304
    jmp     qword ptr [p_ord_304]
cold_ord_304:
    lea     r11, [p_ord_304]
    jmp     ProxyColdDispatch
proxy_ord_304 ENDP

PUBLIC proxy_ord_305
ALIGN 16
proxy_ord_305 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_305
    jmp     qword ptr [p_ord_305]
cold_ord_305:
    lea     r11, [p_ord_305]
    jmp     ProxyColdDispatch
proxy_ord_305 ENDP

PUBLIC proxy_ord_306
ALIGN 16
proxy_ord_306 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_306
    jmp     qword ptr [p_ord_306]
cold_ord_306:
    lea     r11, [p_ord_306]
    jmp     ProxyColdDispatch
proxy_ord_306 ENDP

PUBLIC proxy_ord_307
ALIGN 16
proxy_ord_307 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_307
    jmp     qword ptr [p_ord_307]
cold_ord_307:
    lea     r11, [p_ord_307]
    jmp     ProxyColdDispatch
proxy_ord_307 ENDP

PUBLIC proxy_ord_308
ALIGN 16
proxy_ord_308 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_308
    jmp     qword ptr [p_ord_308]
cold_ord_308:
    lea     r11, [p_ord_308]
    jmp     ProxyColdDispatch
proxy_ord_308 ENDP

PUBLIC proxy_ord_309
ALIGN 16
proxy_ord_309 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_309
    jmp     qword ptr [p_ord_309]
cold_ord_309:
    lea     r11, [p_ord_309]
    jmp     ProxyColdDispatch
proxy_ord_309 ENDP

PUBLIC proxy_ord_310
ALIGN 16
proxy_ord_310 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_310
    jmp     qword ptr [p_ord_310]
cold_ord_310:
    lea     r11, [p_ord_310]
    jmp     ProxyColdDispatch
proxy_ord_310 ENDP

PUBLIC proxy_ord_311
ALIGN 16
proxy_ord_311 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_311
    jmp     qword ptr [p_ord_311]
cold_ord_311:
    lea     r11, [p_ord_311]
    jmp     ProxyColdDispatch
proxy_ord_311 ENDP

PUBLIC proxy_ord_312
ALIGN 16
proxy_ord_312 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_312
    jmp     qword ptr [p_ord_312]
cold_ord_312:
    lea     r11, [p_ord_312]
    jmp     ProxyColdDispatch
proxy_ord_312 ENDP

PUBLIC proxy_ord_313
ALIGN 16
proxy_ord_313 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_313
    jmp     qword ptr [p_ord_313]
cold_ord_313:
    lea     r11, [p_ord_313]
    jmp     ProxyColdDispatch
proxy_ord_313 ENDP

PUBLIC proxy_ord_314
ALIGN 16
proxy_ord_314 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_314
    jmp     qword ptr [p_ord_314]
cold_ord_314:
    lea     r11, [p_ord_314]
    jmp     ProxyColdDispatch
proxy_ord_314 ENDP

PUBLIC proxy_ord_315
ALIGN 16
proxy_ord_315 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_315
    jmp     qword ptr [p_ord_315]
cold_ord_315:
    lea     r11, [p_ord_315]
    jmp     ProxyColdDispatch
proxy_ord_315 ENDP

PUBLIC proxy_ord_316
ALIGN 16
proxy_ord_316 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_316
    jmp     qword ptr [p_ord_316]
cold_ord_316:
    lea     r11, [p_ord_316]
    jmp     ProxyColdDispatch
proxy_ord_316 ENDP

PUBLIC proxy_ord_317
ALIGN 16
proxy_ord_317 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_317
    jmp     qword ptr [p_ord_317]
cold_ord_317:
    lea     r11, [p_ord_317]
    jmp     ProxyColdDispatch
proxy_ord_317 ENDP

PUBLIC proxy_ord_318
ALIGN 16
proxy_ord_318 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_318
    jmp     qword ptr [p_ord_318]
cold_ord_318:
    lea     r11, [p_ord_318]
    jmp     ProxyColdDispatch
proxy_ord_318 ENDP

PUBLIC proxy_ord_319
ALIGN 16
proxy_ord_319 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_319
    jmp     qword ptr [p_ord_319]
cold_ord_319:
    lea     r11, [p_ord_319]
    jmp     ProxyColdDispatch
proxy_ord_319 ENDP

PUBLIC proxy_ord_320
ALIGN 16
proxy_ord_320 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_320
    jmp     qword ptr [p_ord_320]
cold_ord_320:
    lea     r11, [p_ord_320]
    jmp     ProxyColdDispatch
proxy_ord_320 ENDP

PUBLIC proxy_ord_321
ALIGN 16
proxy_ord_321 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_321
    jmp     qword ptr [p_ord_321]
cold_ord_321:
    lea     r11, [p_ord_321]
    jmp     ProxyColdDispatch
proxy_ord_321 ENDP

PUBLIC proxy_ord_322
ALIGN 16
proxy_ord_322 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_322
    jmp     qword ptr [p_ord_322]
cold_ord_322:
    lea     r11, [p_ord_322]
    jmp     ProxyColdDispatch
proxy_ord_322 ENDP

PUBLIC proxy_ord_323
ALIGN 16
proxy_ord_323 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_323
    jmp     qword ptr [p_ord_323]
cold_ord_323:
    lea     r11, [p_ord_323]
    jmp     ProxyColdDispatch
proxy_ord_323 ENDP

PUBLIC proxy_ord_324
ALIGN 16
proxy_ord_324 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_324
    jmp     qword ptr [p_ord_324]
cold_ord_324:
    lea     r11, [p_ord_324]
    jmp     ProxyColdDispatch
proxy_ord_324 ENDP

PUBLIC proxy_ord_325
ALIGN 16
proxy_ord_325 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_325
    jmp     qword ptr [p_ord_325]
cold_ord_325:
    lea     r11, [p_ord_325]
    jmp     ProxyColdDispatch
proxy_ord_325 ENDP

PUBLIC proxy_ord_326
ALIGN 16
proxy_ord_326 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_326
    jmp     qword ptr [p_ord_326]
cold_ord_326:
    lea     r11, [p_ord_326]
    jmp     ProxyColdDispatch
proxy_ord_326 ENDP

PUBLIC proxy_ord_327
ALIGN 16
proxy_ord_327 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_327
    jmp     qword ptr [p_ord_327]
cold_ord_327:
    lea     r11, [p_ord_327]
    jmp     ProxyColdDispatch
proxy_ord_327 ENDP

PUBLIC proxy_ord_328
ALIGN 16
proxy_ord_328 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_328
    jmp     qword ptr [p_ord_328]
cold_ord_328:
    lea     r11, [p_ord_328]
    jmp     ProxyColdDispatch
proxy_ord_328 ENDP

PUBLIC proxy_ord_329
ALIGN 16
proxy_ord_329 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_329
    jmp     qword ptr [p_ord_329]
cold_ord_329:
    lea     r11, [p_ord_329]
    jmp     ProxyColdDispatch
proxy_ord_329 ENDP

PUBLIC proxy_ord_330
ALIGN 16
proxy_ord_330 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_330
    jmp     qword ptr [p_ord_330]
cold_ord_330:
    lea     r11, [p_ord_330]
    jmp     ProxyColdDispatch
proxy_ord_330 ENDP

PUBLIC proxy_ord_331
ALIGN 16
proxy_ord_331 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_331
    jmp     qword ptr [p_ord_331]
cold_ord_331:
    lea     r11, [p_ord_331]
    jmp     ProxyColdDispatch
proxy_ord_331 ENDP

PUBLIC proxy_ord_332
ALIGN 16
proxy_ord_332 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_332
    jmp     qword ptr [p_ord_332]
cold_ord_332:
    lea     r11, [p_ord_332]
    jmp     ProxyColdDispatch
proxy_ord_332 ENDP

PUBLIC proxy_ord_333
ALIGN 16
proxy_ord_333 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_333
    jmp     qword ptr [p_ord_333]
cold_ord_333:
    lea     r11, [p_ord_333]
    jmp     ProxyColdDispatch
proxy_ord_333 ENDP

PUBLIC proxy_ord_334
ALIGN 16
proxy_ord_334 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_334
    jmp     qword ptr [p_ord_334]
cold_ord_334:
    lea     r11, [p_ord_334]
    jmp     ProxyColdDispatch
proxy_ord_334 ENDP

PUBLIC proxy_ord_335
ALIGN 16
proxy_ord_335 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_335
    jmp     qword ptr [p_ord_335]
cold_ord_335:
    lea     r11, [p_ord_335]
    jmp     ProxyColdDispatch
proxy_ord_335 ENDP

PUBLIC proxy_ord_336
ALIGN 16
proxy_ord_336 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_336
    jmp     qword ptr [p_ord_336]
cold_ord_336:
    lea     r11, [p_ord_336]
    jmp     ProxyColdDispatch
proxy_ord_336 ENDP

PUBLIC proxy_ord_337
ALIGN 16
proxy_ord_337 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_337
    jmp     qword ptr [p_ord_337]
cold_ord_337:
    lea     r11, [p_ord_337]
    jmp     ProxyColdDispatch
proxy_ord_337 ENDP

PUBLIC proxy_ord_338
ALIGN 16
proxy_ord_338 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_338
    jmp     qword ptr [p_ord_338]
cold_ord_338:
    lea     r11, [p_ord_338]
    jmp     ProxyColdDispatch
proxy_ord_338 ENDP

PUBLIC proxy_ord_339
ALIGN 16
proxy_ord_339 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_339
    jmp     qword ptr [p_ord_339]
cold_ord_339:
    lea     r11, [p_ord_339]
    jmp     ProxyColdDispatch
proxy_ord_339 ENDP

PUBLIC proxy_ord_340
ALIGN 16
proxy_ord_340 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_340
    jmp     qword ptr [p_ord_340]
cold_ord_340:
    lea     r11, [p_ord_340]
    jmp     ProxyColdDispatch
proxy_ord_340 ENDP

PUBLIC proxy_ord_341
ALIGN 16
proxy_ord_341 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_341
    jmp     qword ptr [p_ord_341]
cold_ord_341:
    lea     r11, [p_ord_341]
    jmp     ProxyColdDispatch
proxy_ord_341 ENDP

PUBLIC proxy_ord_342
ALIGN 16
proxy_ord_342 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_342
    jmp     qword ptr [p_ord_342]
cold_ord_342:
    lea     r11, [p_ord_342]
    jmp     ProxyColdDispatch
proxy_ord_342 ENDP

PUBLIC proxy_ord_343
ALIGN 16
proxy_ord_343 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_343
    jmp     qword ptr [p_ord_343]
cold_ord_343:
    lea     r11, [p_ord_343]
    jmp     ProxyColdDispatch
proxy_ord_343 ENDP

PUBLIC proxy_ord_344
ALIGN 16
proxy_ord_344 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_344
    jmp     qword ptr [p_ord_344]
cold_ord_344:
    lea     r11, [p_ord_344]
    jmp     ProxyColdDispatch
proxy_ord_344 ENDP

PUBLIC proxy_ord_345
ALIGN 16
proxy_ord_345 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_345
    jmp     qword ptr [p_ord_345]
cold_ord_345:
    lea     r11, [p_ord_345]
    jmp     ProxyColdDispatch
proxy_ord_345 ENDP

PUBLIC proxy_ord_346
ALIGN 16
proxy_ord_346 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_346
    jmp     qword ptr [p_ord_346]
cold_ord_346:
    lea     r11, [p_ord_346]
    jmp     ProxyColdDispatch
proxy_ord_346 ENDP

PUBLIC proxy_ord_347
ALIGN 16
proxy_ord_347 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_347
    jmp     qword ptr [p_ord_347]
cold_ord_347:
    lea     r11, [p_ord_347]
    jmp     ProxyColdDispatch
proxy_ord_347 ENDP

PUBLIC proxy_ord_348
ALIGN 16
proxy_ord_348 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_348
    jmp     qword ptr [p_ord_348]
cold_ord_348:
    lea     r11, [p_ord_348]
    jmp     ProxyColdDispatch
proxy_ord_348 ENDP

PUBLIC proxy_ord_349
ALIGN 16
proxy_ord_349 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_349
    jmp     qword ptr [p_ord_349]
cold_ord_349:
    lea     r11, [p_ord_349]
    jmp     ProxyColdDispatch
proxy_ord_349 ENDP

PUBLIC proxy_ord_350
ALIGN 16
proxy_ord_350 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_350
    jmp     qword ptr [p_ord_350]
cold_ord_350:
    lea     r11, [p_ord_350]
    jmp     ProxyColdDispatch
proxy_ord_350 ENDP

PUBLIC proxy_ord_351
ALIGN 16
proxy_ord_351 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_351
    jmp     qword ptr [p_ord_351]
cold_ord_351:
    lea     r11, [p_ord_351]
    jmp     ProxyColdDispatch
proxy_ord_351 ENDP

PUBLIC proxy_ord_352
ALIGN 16
proxy_ord_352 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_352
    jmp     qword ptr [p_ord_352]
cold_ord_352:
    lea     r11, [p_ord_352]
    jmp     ProxyColdDispatch
proxy_ord_352 ENDP

PUBLIC proxy_ord_353
ALIGN 16
proxy_ord_353 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_353
    jmp     qword ptr [p_ord_353]
cold_ord_353:
    lea     r11, [p_ord_353]
    jmp     ProxyColdDispatch
proxy_ord_353 ENDP

PUBLIC proxy_ord_354
ALIGN 16
proxy_ord_354 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_354
    jmp     qword ptr [p_ord_354]
cold_ord_354:
    lea     r11, [p_ord_354]
    jmp     ProxyColdDispatch
proxy_ord_354 ENDP

PUBLIC proxy_ord_355
ALIGN 16
proxy_ord_355 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_355
    jmp     qword ptr [p_ord_355]
cold_ord_355:
    lea     r11, [p_ord_355]
    jmp     ProxyColdDispatch
proxy_ord_355 ENDP

PUBLIC proxy_ord_356
ALIGN 16
proxy_ord_356 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_356
    jmp     qword ptr [p_ord_356]
cold_ord_356:
    lea     r11, [p_ord_356]
    jmp     ProxyColdDispatch
proxy_ord_356 ENDP

PUBLIC proxy_ord_357
ALIGN 16
proxy_ord_357 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_357
    jmp     qword ptr [p_ord_357]
cold_ord_357:
    lea     r11, [p_ord_357]
    jmp     ProxyColdDispatch
proxy_ord_357 ENDP

PUBLIC proxy_ord_358
ALIGN 16
proxy_ord_358 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_358
    jmp     qword ptr [p_ord_358]
cold_ord_358:
    lea     r11, [p_ord_358]
    jmp     ProxyColdDispatch
proxy_ord_358 ENDP

PUBLIC proxy_ord_359
ALIGN 16
proxy_ord_359 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_359
    jmp     qword ptr [p_ord_359]
cold_ord_359:
    lea     r11, [p_ord_359]
    jmp     ProxyColdDispatch
proxy_ord_359 ENDP

PUBLIC proxy_ord_360
ALIGN 16
proxy_ord_360 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_360
    jmp     qword ptr [p_ord_360]
cold_ord_360:
    lea     r11, [p_ord_360]
    jmp     ProxyColdDispatch
proxy_ord_360 ENDP

PUBLIC proxy_ord_361
ALIGN 16
proxy_ord_361 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_361
    jmp     qword ptr [p_ord_361]
cold_ord_361:
    lea     r11, [p_ord_361]
    jmp     ProxyColdDispatch
proxy_ord_361 ENDP

PUBLIC proxy_ord_362
ALIGN 16
proxy_ord_362 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_362
    jmp     qword ptr [p_ord_362]
cold_ord_362:
    lea     r11, [p_ord_362]
    jmp     ProxyColdDispatch
proxy_ord_362 ENDP

PUBLIC proxy_ord_363
ALIGN 16
proxy_ord_363 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_363
    jmp     qword ptr [p_ord_363]
cold_ord_363:
    lea     r11, [p_ord_363]
    jmp     ProxyColdDispatch
proxy_ord_363 ENDP

PUBLIC proxy_ord_364
ALIGN 16
proxy_ord_364 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_364
    jmp     qword ptr [p_ord_364]
cold_ord_364:
    lea     r11, [p_ord_364]
    jmp     ProxyColdDispatch
proxy_ord_364 ENDP

PUBLIC proxy_ord_365
ALIGN 16
proxy_ord_365 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_365
    jmp     qword ptr [p_ord_365]
cold_ord_365:
    lea     r11, [p_ord_365]
    jmp     ProxyColdDispatch
proxy_ord_365 ENDP

PUBLIC proxy_ord_366
ALIGN 16
proxy_ord_366 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_366
    jmp     qword ptr [p_ord_366]
cold_ord_366:
    lea     r11, [p_ord_366]
    jmp     ProxyColdDispatch
proxy_ord_366 ENDP

PUBLIC proxy_ord_367
ALIGN 16
proxy_ord_367 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_367
    jmp     qword ptr [p_ord_367]
cold_ord_367:
    lea     r11, [p_ord_367]
    jmp     ProxyColdDispatch
proxy_ord_367 ENDP

PUBLIC proxy_ord_368
ALIGN 16
proxy_ord_368 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_368
    jmp     qword ptr [p_ord_368]
cold_ord_368:
    lea     r11, [p_ord_368]
    jmp     ProxyColdDispatch
proxy_ord_368 ENDP

PUBLIC proxy_ord_369
ALIGN 16
proxy_ord_369 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_369
    jmp     qword ptr [p_ord_369]
cold_ord_369:
    lea     r11, [p_ord_369]
    jmp     ProxyColdDispatch
proxy_ord_369 ENDP

PUBLIC proxy_ord_370
ALIGN 16
proxy_ord_370 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_370
    jmp     qword ptr [p_ord_370]
cold_ord_370:
    lea     r11, [p_ord_370]
    jmp     ProxyColdDispatch
proxy_ord_370 ENDP

PUBLIC proxy_ord_371
ALIGN 16
proxy_ord_371 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_371
    jmp     qword ptr [p_ord_371]
cold_ord_371:
    lea     r11, [p_ord_371]
    jmp     ProxyColdDispatch
proxy_ord_371 ENDP

PUBLIC proxy_ord_372
ALIGN 16
proxy_ord_372 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_372
    jmp     qword ptr [p_ord_372]
cold_ord_372:
    lea     r11, [p_ord_372]
    jmp     ProxyColdDispatch
proxy_ord_372 ENDP

PUBLIC proxy_ord_373
ALIGN 16
proxy_ord_373 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_373
    jmp     qword ptr [p_ord_373]
cold_ord_373:
    lea     r11, [p_ord_373]
    jmp     ProxyColdDispatch
proxy_ord_373 ENDP

PUBLIC proxy_ord_374
ALIGN 16
proxy_ord_374 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_374
    jmp     qword ptr [p_ord_374]
cold_ord_374:
    lea     r11, [p_ord_374]
    jmp     ProxyColdDispatch
proxy_ord_374 ENDP

PUBLIC proxy_ord_375
ALIGN 16
proxy_ord_375 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_375
    jmp     qword ptr [p_ord_375]
cold_ord_375:
    lea     r11, [p_ord_375]
    jmp     ProxyColdDispatch
proxy_ord_375 ENDP

PUBLIC proxy_ord_376
ALIGN 16
proxy_ord_376 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_376
    jmp     qword ptr [p_ord_376]
cold_ord_376:
    lea     r11, [p_ord_376]
    jmp     ProxyColdDispatch
proxy_ord_376 ENDP

PUBLIC proxy_ord_377
ALIGN 16
proxy_ord_377 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_377
    jmp     qword ptr [p_ord_377]
cold_ord_377:
    lea     r11, [p_ord_377]
    jmp     ProxyColdDispatch
proxy_ord_377 ENDP

PUBLIC proxy_ord_378
ALIGN 16
proxy_ord_378 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_378
    jmp     qword ptr [p_ord_378]
cold_ord_378:
    lea     r11, [p_ord_378]
    jmp     ProxyColdDispatch
proxy_ord_378 ENDP

PUBLIC proxy_ord_379
ALIGN 16
proxy_ord_379 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_379
    jmp     qword ptr [p_ord_379]
cold_ord_379:
    lea     r11, [p_ord_379]
    jmp     ProxyColdDispatch
proxy_ord_379 ENDP

PUBLIC proxy_ord_380
ALIGN 16
proxy_ord_380 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_380
    jmp     qword ptr [p_ord_380]
cold_ord_380:
    lea     r11, [p_ord_380]
    jmp     ProxyColdDispatch
proxy_ord_380 ENDP

PUBLIC proxy_ord_381
ALIGN 16
proxy_ord_381 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_381
    jmp     qword ptr [p_ord_381]
cold_ord_381:
    lea     r11, [p_ord_381]
    jmp     ProxyColdDispatch
proxy_ord_381 ENDP

PUBLIC proxy_ord_382
ALIGN 16
proxy_ord_382 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_382
    jmp     qword ptr [p_ord_382]
cold_ord_382:
    lea     r11, [p_ord_382]
    jmp     ProxyColdDispatch
proxy_ord_382 ENDP

PUBLIC proxy_ord_383
ALIGN 16
proxy_ord_383 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_383
    jmp     qword ptr [p_ord_383]
cold_ord_383:
    lea     r11, [p_ord_383]
    jmp     ProxyColdDispatch
proxy_ord_383 ENDP

PUBLIC proxy_ord_384
ALIGN 16
proxy_ord_384 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_384
    jmp     qword ptr [p_ord_384]
cold_ord_384:
    lea     r11, [p_ord_384]
    jmp     ProxyColdDispatch
proxy_ord_384 ENDP

PUBLIC proxy_ord_385
ALIGN 16
proxy_ord_385 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_385
    jmp     qword ptr [p_ord_385]
cold_ord_385:
    lea     r11, [p_ord_385]
    jmp     ProxyColdDispatch
proxy_ord_385 ENDP

PUBLIC proxy_ord_386
ALIGN 16
proxy_ord_386 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_386
    jmp     qword ptr [p_ord_386]
cold_ord_386:
    lea     r11, [p_ord_386]
    jmp     ProxyColdDispatch
proxy_ord_386 ENDP

PUBLIC proxy_ord_387
ALIGN 16
proxy_ord_387 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_387
    jmp     qword ptr [p_ord_387]
cold_ord_387:
    lea     r11, [p_ord_387]
    jmp     ProxyColdDispatch
proxy_ord_387 ENDP

PUBLIC proxy_ord_388
ALIGN 16
proxy_ord_388 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_388
    jmp     qword ptr [p_ord_388]
cold_ord_388:
    lea     r11, [p_ord_388]
    jmp     ProxyColdDispatch
proxy_ord_388 ENDP

PUBLIC proxy_ord_389
ALIGN 16
proxy_ord_389 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_389
    jmp     qword ptr [p_ord_389]
cold_ord_389:
    lea     r11, [p_ord_389]
    jmp     ProxyColdDispatch
proxy_ord_389 ENDP

PUBLIC proxy_ord_390
ALIGN 16
proxy_ord_390 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_390
    jmp     qword ptr [p_ord_390]
cold_ord_390:
    lea     r11, [p_ord_390]
    jmp     ProxyColdDispatch
proxy_ord_390 ENDP

PUBLIC proxy_ord_391
ALIGN 16
proxy_ord_391 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_391
    jmp     qword ptr [p_ord_391]
cold_ord_391:
    lea     r11, [p_ord_391]
    jmp     ProxyColdDispatch
proxy_ord_391 ENDP

PUBLIC proxy_ord_392
ALIGN 16
proxy_ord_392 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_392
    jmp     qword ptr [p_ord_392]
cold_ord_392:
    lea     r11, [p_ord_392]
    jmp     ProxyColdDispatch
proxy_ord_392 ENDP

PUBLIC proxy_ord_393
ALIGN 16
proxy_ord_393 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_393
    jmp     qword ptr [p_ord_393]
cold_ord_393:
    lea     r11, [p_ord_393]
    jmp     ProxyColdDispatch
proxy_ord_393 ENDP

PUBLIC proxy_ord_394
ALIGN 16
proxy_ord_394 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_394
    jmp     qword ptr [p_ord_394]
cold_ord_394:
    lea     r11, [p_ord_394]
    jmp     ProxyColdDispatch
proxy_ord_394 ENDP

PUBLIC proxy_ord_395
ALIGN 16
proxy_ord_395 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_395
    jmp     qword ptr [p_ord_395]
cold_ord_395:
    lea     r11, [p_ord_395]
    jmp     ProxyColdDispatch
proxy_ord_395 ENDP

PUBLIC proxy_ord_396
ALIGN 16
proxy_ord_396 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_396
    jmp     qword ptr [p_ord_396]
cold_ord_396:
    lea     r11, [p_ord_396]
    jmp     ProxyColdDispatch
proxy_ord_396 ENDP

PUBLIC proxy_ord_397
ALIGN 16
proxy_ord_397 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_397
    jmp     qword ptr [p_ord_397]
cold_ord_397:
    lea     r11, [p_ord_397]
    jmp     ProxyColdDispatch
proxy_ord_397 ENDP

PUBLIC proxy_ord_398
ALIGN 16
proxy_ord_398 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_398
    jmp     qword ptr [p_ord_398]
cold_ord_398:
    lea     r11, [p_ord_398]
    jmp     ProxyColdDispatch
proxy_ord_398 ENDP

PUBLIC proxy_ord_399
ALIGN 16
proxy_ord_399 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_399
    jmp     qword ptr [p_ord_399]
cold_ord_399:
    lea     r11, [p_ord_399]
    jmp     ProxyColdDispatch
proxy_ord_399 ENDP

PUBLIC proxy_ord_400
ALIGN 16
proxy_ord_400 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_400
    jmp     qword ptr [p_ord_400]
cold_ord_400:
    lea     r11, [p_ord_400]
    jmp     ProxyColdDispatch
proxy_ord_400 ENDP

PUBLIC proxy_ord_401
ALIGN 16
proxy_ord_401 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_401
    jmp     qword ptr [p_ord_401]
cold_ord_401:
    lea     r11, [p_ord_401]
    jmp     ProxyColdDispatch
proxy_ord_401 ENDP

PUBLIC proxy_ord_402
ALIGN 16
proxy_ord_402 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_402
    jmp     qword ptr [p_ord_402]
cold_ord_402:
    lea     r11, [p_ord_402]
    jmp     ProxyColdDispatch
proxy_ord_402 ENDP

PUBLIC proxy_ord_403
ALIGN 16
proxy_ord_403 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_403
    jmp     qword ptr [p_ord_403]
cold_ord_403:
    lea     r11, [p_ord_403]
    jmp     ProxyColdDispatch
proxy_ord_403 ENDP

PUBLIC proxy_ord_404
ALIGN 16
proxy_ord_404 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_404
    jmp     qword ptr [p_ord_404]
cold_ord_404:
    lea     r11, [p_ord_404]
    jmp     ProxyColdDispatch
proxy_ord_404 ENDP

PUBLIC proxy_ord_405
ALIGN 16
proxy_ord_405 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_405
    jmp     qword ptr [p_ord_405]
cold_ord_405:
    lea     r11, [p_ord_405]
    jmp     ProxyColdDispatch
proxy_ord_405 ENDP

PUBLIC proxy_ord_406
ALIGN 16
proxy_ord_406 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_406
    jmp     qword ptr [p_ord_406]
cold_ord_406:
    lea     r11, [p_ord_406]
    jmp     ProxyColdDispatch
proxy_ord_406 ENDP

PUBLIC proxy_ord_407
ALIGN 16
proxy_ord_407 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_407
    jmp     qword ptr [p_ord_407]
cold_ord_407:
    lea     r11, [p_ord_407]
    jmp     ProxyColdDispatch
proxy_ord_407 ENDP

PUBLIC proxy_ord_408
ALIGN 16
proxy_ord_408 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_408
    jmp     qword ptr [p_ord_408]
cold_ord_408:
    lea     r11, [p_ord_408]
    jmp     ProxyColdDispatch
proxy_ord_408 ENDP

PUBLIC proxy_ord_409
ALIGN 16
proxy_ord_409 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_409
    jmp     qword ptr [p_ord_409]
cold_ord_409:
    lea     r11, [p_ord_409]
    jmp     ProxyColdDispatch
proxy_ord_409 ENDP

PUBLIC proxy_ord_410
ALIGN 16
proxy_ord_410 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_410
    jmp     qword ptr [p_ord_410]
cold_ord_410:
    lea     r11, [p_ord_410]
    jmp     ProxyColdDispatch
proxy_ord_410 ENDP

PUBLIC proxy_ord_411
ALIGN 16
proxy_ord_411 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_411
    jmp     qword ptr [p_ord_411]
cold_ord_411:
    lea     r11, [p_ord_411]
    jmp     ProxyColdDispatch
proxy_ord_411 ENDP

PUBLIC proxy_ord_412
ALIGN 16
proxy_ord_412 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_412
    jmp     qword ptr [p_ord_412]
cold_ord_412:
    lea     r11, [p_ord_412]
    jmp     ProxyColdDispatch
proxy_ord_412 ENDP

PUBLIC proxy_ord_413
ALIGN 16
proxy_ord_413 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_413
    jmp     qword ptr [p_ord_413]
cold_ord_413:
    lea     r11, [p_ord_413]
    jmp     ProxyColdDispatch
proxy_ord_413 ENDP

PUBLIC proxy_ord_414
ALIGN 16
proxy_ord_414 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_414
    jmp     qword ptr [p_ord_414]
cold_ord_414:
    lea     r11, [p_ord_414]
    jmp     ProxyColdDispatch
proxy_ord_414 ENDP

PUBLIC proxy_ord_415
ALIGN 16
proxy_ord_415 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_415
    jmp     qword ptr [p_ord_415]
cold_ord_415:
    lea     r11, [p_ord_415]
    jmp     ProxyColdDispatch
proxy_ord_415 ENDP

PUBLIC proxy_ord_416
ALIGN 16
proxy_ord_416 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_416
    jmp     qword ptr [p_ord_416]
cold_ord_416:
    lea     r11, [p_ord_416]
    jmp     ProxyColdDispatch
proxy_ord_416 ENDP

PUBLIC proxy_ord_417
ALIGN 16
proxy_ord_417 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_417
    jmp     qword ptr [p_ord_417]
cold_ord_417:
    lea     r11, [p_ord_417]
    jmp     ProxyColdDispatch
proxy_ord_417 ENDP

PUBLIC proxy_ord_418
ALIGN 16
proxy_ord_418 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_418
    jmp     qword ptr [p_ord_418]
cold_ord_418:
    lea     r11, [p_ord_418]
    jmp     ProxyColdDispatch
proxy_ord_418 ENDP

PUBLIC proxy_ord_419
ALIGN 16
proxy_ord_419 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_419
    jmp     qword ptr [p_ord_419]
cold_ord_419:
    lea     r11, [p_ord_419]
    jmp     ProxyColdDispatch
proxy_ord_419 ENDP

PUBLIC proxy_ord_420
ALIGN 16
proxy_ord_420 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_420
    jmp     qword ptr [p_ord_420]
cold_ord_420:
    lea     r11, [p_ord_420]
    jmp     ProxyColdDispatch
proxy_ord_420 ENDP

PUBLIC proxy_ord_421
ALIGN 16
proxy_ord_421 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_421
    jmp     qword ptr [p_ord_421]
cold_ord_421:
    lea     r11, [p_ord_421]
    jmp     ProxyColdDispatch
proxy_ord_421 ENDP

PUBLIC proxy_ord_422
ALIGN 16
proxy_ord_422 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_422
    jmp     qword ptr [p_ord_422]
cold_ord_422:
    lea     r11, [p_ord_422]
    jmp     ProxyColdDispatch
proxy_ord_422 ENDP

PUBLIC proxy_ord_423
ALIGN 16
proxy_ord_423 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_423
    jmp     qword ptr [p_ord_423]
cold_ord_423:
    lea     r11, [p_ord_423]
    jmp     ProxyColdDispatch
proxy_ord_423 ENDP

PUBLIC proxy_ord_424
ALIGN 16
proxy_ord_424 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_424
    jmp     qword ptr [p_ord_424]
cold_ord_424:
    lea     r11, [p_ord_424]
    jmp     ProxyColdDispatch
proxy_ord_424 ENDP

PUBLIC proxy_ord_425
ALIGN 16
proxy_ord_425 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_425
    jmp     qword ptr [p_ord_425]
cold_ord_425:
    lea     r11, [p_ord_425]
    jmp     ProxyColdDispatch
proxy_ord_425 ENDP

PUBLIC proxy_ord_426
ALIGN 16
proxy_ord_426 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_426
    jmp     qword ptr [p_ord_426]
cold_ord_426:
    lea     r11, [p_ord_426]
    jmp     ProxyColdDispatch
proxy_ord_426 ENDP

PUBLIC proxy_ord_427
ALIGN 16
proxy_ord_427 PROC
    cmp     dword ptr [g_proxyFastPath], 0
    je      cold_ord_427
    jmp     qword ptr [p_ord_427]
cold_ord_427:
    lea     r11, [p_ord_427]
    jmp     ProxyColdDispatch
proxy_ord_427 ENDP

END
