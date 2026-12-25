/* REXX */
/* PORT TRADING & HAGGLING INTERFACE (MENU-DRIVEN + QUICK TRADE) */
THISPORT = STRIP(KPORT)
IF THISPORT = '' THEN DO
   ERRMSG = 'There is no port in this sector.'
   RETURN
END

sellaccept.1 = "You drive a hard bargain, we'll let you have them for that."
sellaccept.2 = "You'll drive me out of business, but I'll take it."
sellaccept.3 = "I'll take it, but next time buy me lunch before you screw me."
sellaccept.4 = "You're a thief, but so am I, so I'll take it."
sellaccept.5 = "One day I'll meet an honest trader. Obviously not today. Okay."
sellaccept.0 = 5

sellrefuse.1 = "What do I look like? A fool? That offer is an insult!"
sellrefuse.2 = "Not even close, pal."
sellrefuse.3 = "I have a wife and mistress to support! No deal."
sellrefuse.4 = "If you want to screw me that bad, buy me a ring first."
sellrefuse.5 = "That offer is so offensive, I'm not even going to reply."
sellrefuse.0 = 5

buyaccept.1 = "Alright, I'll pay that."
buyaccept.2 = "Fine, you drive a hard bargain."
buyaccept.3 = "My kids won't eat tonight, but fine! Unload them."
buyaccept.4 = "Fine! I'll take it, but get out of here!"
buyaccept.5 = "I'll never get my money back, but it's worth it to be rid of you!"
buyaccept.0 = 5

buyrefuse.1 = "Do I have rescue mission tattooed to my forehead? No way!"
buyrefuse.2 = "Those aren't worth anything close to that!"
buyrefuse.3 = "I wouldn't give my mother that price!"
buyrefuse.4 = "I'm not a government agency. No welfare here. No deal."
buyrefuse.5 = "Even if you were cute I wouldn't buy at that price... And you're not."
buyrefuse.0 = 5

CALL READPORT THISPORT
IF STRIP(TNAME) = '' THEN DO
   ERRMSG = 'Unable to contact port.'
   RETURN
END

/* Ensure non-zero base prices */
IF \DATATYPE(STRIP(TFPRICE), 'W') | STRIP(TFPRICE) < 10 THEN TFPRICE = 10
IF \DATATYPE(STRIP(TEPRICE), 'W') | STRIP(TEPRICE) < 10 THEN TEPRICE = 10
IF \DATATYPE(STRIP(TMPRICE), 'W') | STRIP(TMPRICE) < 10 THEN TMPRICE = 10

PORTMSG = COPIES(' ', 75)
PRTLEAVING = 0
DO WHILE PRTLEAVING = 0
   CALL PORTSCREEN
END
RETURN

PORTSCREEN:
   CALL PORTMARKET
   FREEHOLDS = STRIP(HOLDS) - (STRIP(FOOD) + STRIP(EQUIP) + STRIP(MATL))

   IF SELLING_FOOD = 1 THEN FMODE = 'Port Selling' ; ELSE FMODE = 'Port Buying '
   IF SELLING_EQUIP = 1 THEN EMODE = 'Port Selling' ; ELSE EMODE = 'Port Buying '
   IF SELLING_MATL = 1 THEN MMODE = 'Port Selling' ; ELSE MMODE = 'Port Buying '

   ADDRESS FSS
   CALL FSSCLOSE
   CALL FSSINIT
   CALL FSSTITLE 'PORT TRADING TERMINAL - ' || STRIP(TNAME), #PROT
   CALL FSSTEXT 'Commodity', 4, 3, , #PROT + #WHITE
   CALL FSSTEXT 'Port Stock', 4, 19, , #PROT + #WHITE
   CALL FSSTEXT 'Market', 4, 32, , #PROT + #WHITE
   CALL FSSTEXT 'Base Price', 4, 47, , #PROT + #WHITE
   CALL FSSTEXT 'On Ship', 4, 60, , #PROT + #WHITE

   CALL FSSTEXT '1. Food     ', 6, 3, , #PROT + #GREEN
   CALL FSSTEXT RIGHTADJ(TFOOD, 10), 6, 19, , #PROT + #YELLOW
   CALL FSSTEXT FMODE, 6, 32, , #PROT + #TURQ
   CALL FSSTEXT RIGHTADJ(TFPRICE, 8), 6, 47, , #PROT + #YELLOW
   CALL FSSTEXT RIGHTADJ(FOOD, 8), 6, 60, , #PROT + #WHITE

   CALL FSSTEXT '2. Equipment', 7, 3, , #PROT + #GREEN
   CALL FSSTEXT RIGHTADJ(TEQUIP, 10), 7, 19, , #PROT + #YELLOW
   CALL FSSTEXT EMODE, 7, 32, , #PROT + #TURQ
   CALL FSSTEXT RIGHTADJ(TEPRICE, 8), 7, 47, , #PROT + #YELLOW
   CALL FSSTEXT RIGHTADJ(EQUIP, 8), 7, 60, , #PROT + #WHITE

   CALL FSSTEXT '3. Material ', 8, 3, , #PROT + #GREEN
   CALL FSSTEXT RIGHTADJ(TMATL, 10), 8, 19, , #PROT + #YELLOW
   CALL FSSTEXT MMODE, 8, 32, , #PROT + #TURQ
   CALL FSSTEXT RIGHTADJ(TMPRICE, 8), 8, 47, , #PROT + #YELLOW
   CALL FSSTEXT RIGHTADJ(MATL, 8), 8, 60, , #PROT + #WHITE

   CALL FSSTEXT 'Ship Credits: ' || STRIP(MONEY), 11, 3, , #PROT + #YELLOW
   CALL FSSTEXT 'Free Holds:   ' || FREEHOLDS || ' / ' || STRIP(HOLDS), 12, 3, , #PROT + #YELLOW

   CALL FSSTEXT 'Select commodity (1-3) to Trade / Haggle:', 15, 3, , #PROT + #GREEN
   CALL FSSFIELD 'ZSEL', 15, 46, 1, #YELLOW + #USCORE, ''

   CALL FSSTEXT 'Quick Trade Shortcuts:', 18, 3, , #PROT + #TURQ
   CALL FSSTEXT '<PFK04> Auto-Sell ALL cargo   <PFK05> Auto-Buy MAX holds', 19, 5, , #PROT + #WHITE
   CALL FSSTEXT '<PFK06> Galactic Bank (Savings / Loans)', 20, 5, , #PROT + #WHITE
   CALL FSSTEXT '<ENTER> Open Trade/Haggle   <PFK03> Undock', 22, 3, , #PROT + #PINK
   CALL FSSTEXT LEFT(PORTMSG, 75), 24, 3, , #PROT + #YELLOW
   PORTMSG = COPIES(' ', 75)

   IF MACQ_POS <= MACQ.0 THEN DO
      CALL MACRO_POP ''
      RKEY = MAC_KEY
      PSEL = MAC_VAL
   END
   ELSE DO
      CALL FSSCURSOR 'ZSEL'
      RKEY = FSSREFRESH()
      PSEL = STRIP(FSSFGET('ZSEL'))
      CALL HIST_REC RKEY, PSEL
   END
   CALL FSSCLOSE

   SELECT
      WHEN RKEY = #PFK03 THEN PRTLEAVING = 1
      WHEN RKEY = #PFK04 THEN CALL QUICK_SELL
      WHEN RKEY = #PFK05 THEN CALL QUICK_BUY
      WHEN RKEY = #PFK06 THEN CALL TRBANK
      WHEN RKEY = #ENTER THEN DO
         IF WORDPOS(PSEL, '1 2 3') > 0 THEN
            CALL TRADE_ITEM PSEL
         ELSE IF PSEL <> '' THEN
            PORTMSG = 'Enter 1 (Food), 2 (Equipment), or 3 (Material).'
      END
      OTHERWISE NOP
   END
   RETURN

QUICK_SELL:
   /* Automatically sell all ship cargo that this port is buying */
   SOLD_TOT = 0
   EARNED = 0
   IF SELLING_FOOD <> 1 & STRIP(FOOD) > 0 THEN DO
      Q = STRIP(FOOD)
      EARNED = EARNED + (Q * STRIP(TFPRICE))
      TFOOD = STRIP(TFOOD) + Q
      FOOD = 0
      SOLD_TOT = SOLD_TOT + Q
   END
   IF SELLING_EQUIP <> 1 & STRIP(EQUIP) > 0 THEN DO
      Q = STRIP(EQUIP)
      EARNED = EARNED + (Q * STRIP(TEPRICE))
      TEQUIP = STRIP(TEQUIP) + Q
      EQUIP = 0
      SOLD_TOT = SOLD_TOT + Q
   END
   IF SELLING_MATL <> 1 & STRIP(MATL) > 0 THEN DO
      Q = STRIP(MATL)
      EARNED = EARNED + (Q * STRIP(TMPRICE))
      TMATL = STRIP(TMATL) + Q
      MATL = 0
      SOLD_TOT = SOLD_TOT + Q
   END
   IF SOLD_TOT = 0 THEN DO
      PORTMSG = 'You have no cargo onboard that this port is buying.'
      RETURN
   END
   MONEY = STRIP(MONEY) + EARNED
   CALL UPDATEUSER
   CALL UPDATEPORT
   PORTMSG = 'Sold ' || SOLD_TOT || ' holds for ' || EARNED || ' credits!'
   RETURN

QUICK_BUY:
   /* Automatically fill free holds with whatever this port is selling */
   FREEHOLDS = STRIP(HOLDS) - (STRIP(FOOD) + STRIP(EQUIP) + STRIP(MATL))
   IF FREEHOLDS <= 0 THEN DO
      PORTMSG = 'Your cargo holds are already full!'
      RETURN
   END
   SELECT
      WHEN SELLING_FOOD = 1 THEN DO
         PNAME_C = 'Food' ; BPRICE = STRIP(TFPRICE) ; PSTOCK = STRIP(TFOOD)
      END
      WHEN SELLING_EQUIP = 1 THEN DO
         PNAME_C = 'Equipment' ; BPRICE = STRIP(TEPRICE) ; PSTOCK = STRIP(TEQUIP)
      END
      OTHERWISE DO
         PNAME_C = 'Material' ; BPRICE = STRIP(TMPRICE) ; PSTOCK = STRIP(TMATL)
      END
   END
   AFFORD = TRUNC(STRIP(MONEY) / BPRICE)
   QTY = MIN(FREEHOLDS, MIN(PSTOCK, AFFORD))
   IF QTY <= 0 THEN DO
      IF AFFORD <= 0 THEN
         PORTMSG = 'Not enough credits to buy even 1 unit of ' || PNAME_C || '.'
      ELSE
         PORTMSG = 'Port is out of ' || PNAME_C || '.'
      RETURN
   END
   COST = QTY * BPRICE
   MONEY = STRIP(MONEY) - COST
   TBANK = STRIP(TBANK) + COST
   SELECT
      WHEN SELLING_FOOD = 1 THEN DO ; TFOOD = PSTOCK - QTY ; FOOD = STRIP(FOOD) + QTY ; END
      WHEN SELLING_EQUIP = 1 THEN DO ; TEQUIP = PSTOCK - QTY ; EQUIP = STRIP(EQUIP) + QTY ; END
      OTHERWISE DO ; TMATL = PSTOCK - QTY ; MATL = STRIP(MATL) + QTY ; END
   END
   CALL UPDATEUSER
   CALL UPDATEPORT
   PORTMSG = 'Bought ' || QTY || ' ' || PNAME_C || ' for ' || COST || ' credits!'
   RETURN

TRADE_ITEM:
   /* Guided trade & haggle screen for commodity 1, 2, or 3 */
   ARG PROD
   FREEHOLDS = STRIP(HOLDS) - (STRIP(FOOD) + STRIP(EQUIP) + STRIP(MATL))
   SELECT
      WHEN PROD = 1 THEN DO
         CNAME = 'Food' ; IS_SELL = SELLING_FOOD
         BPRICE = STRIP(TFPRICE) ; PSTOCK = STRIP(TFOOD) ; SHCARGO = STRIP(FOOD)
      END
      WHEN PROD = 2 THEN DO
         CNAME = 'Equipment' ; IS_SELL = SELLING_EQUIP
         BPRICE = STRIP(TEPRICE) ; PSTOCK = STRIP(TEQUIP) ; SHCARGO = STRIP(EQUIP)
      END
      OTHERWISE DO
         CNAME = 'Material' ; IS_SELL = SELLING_MATL
         BPRICE = STRIP(TMPRICE) ; PSTOCK = STRIP(TMATL) ; SHCARGO = STRIP(MATL)
      END
   END

   IF IS_SELL = 1 THEN DO
      ACT_LABEL = 'BUYING ' || CNAME || ' FROM PORT'
      AFFORD = TRUNC(STRIP(MONEY) / BPRICE)
      MAXQTY = MIN(FREEHOLDS, MIN(PSTOCK, AFFORD))
      IF MAXQTY <= 0 THEN DO
         IF FREEHOLDS <= 0 THEN PORTMSG = 'No free holds left to buy ' || CNAME || '.'
         ELSE IF PSTOCK <= 0 THEN PORTMSG = 'Port is out of ' || CNAME || '.'
         ELSE PORTMSG = 'Not enough credits to buy ' || CNAME || '.'
         RETURN
      END
      HINT = 'Lower the price to haggle for a discount (or accept base price).'
   END
   ELSE DO
      ACT_LABEL = 'SELLING ' || CNAME || ' TO PORT'
      MAXQTY = SHCARGO
      IF MAXQTY <= 0 THEN DO
         PORTMSG = 'You have no ' || CNAME || ' onboard to sell.'
         RETURN
      END
      HINT = 'Raise the price to haggle for more credits (or accept base price).'
   END

   DEF_QTY = MAXQTY
   DEF_PRC = BPRICE
   TRMSG = COPIES(' ', 75)

   DO FOREVER
      ADDRESS FSS
      CALL FSSINIT
      CALL FSSTITLE ACT_LABEL || ' (' || STRIP(TNAME) || ')', #PROT
      CALL FSSTEXT 'Port Base Price: ' || BPRICE || ' credits/unit', 4, 3, , #PROT + #WHITE
      CALL FSSTEXT 'Max Available:   ' || MAXQTY || ' units', 5, 3, , #PROT + #WHITE
      CALL FSSTEXT 'Ship Credits:    ' || STRIP(MONEY), 6, 3, , #PROT + #YELLOW
      CALL FSSTEXT HINT, 8, 3, , #PROT + #TURQ

      CALL FSSTEXT 'Quantity:', 11, 3, , #PROT + #GREEN
      CALL FSSFIELD 'ZQTY', 11, 16, 9, #YELLOW + #USCORE, DEF_QTY || ' '
      CALL FSSTEXT 'Unit Price:', 13, 3, , #PROT + #GREEN
      CALL FSSFIELD 'ZPRC', 13, 16, 9, #YELLOW + #USCORE, DEF_PRC || ' '

      CALL FSSTEXT '<ENTER> Make Offer / Execute Trade   <PFK03> Back to Port Menu', 22, 3, , #PROT + #PINK
      CALL FSSTEXT LEFT(TRMSG, 75), 24, 3, , #PROT + #RED
      TRMSG = COPIES(' ', 75)
      IF MACQ_POS <= MACQ.0 THEN DO
         CALL MACRO_POP DEF_PRC
         TKEY = MAC_KEY
         IN_QTY = DEF_QTY
         IN_PRC = MAC_VAL
      END
      ELSE DO
         CALL FSSCURSOR 'ZPRC'
         TKEY = FSSREFRESH()
         IN_QTY = STRIP(FSSFGET('ZQTY'))
         IN_PRC = STRIP(FSSFGET('ZPRC'))
         IF IN_PRC = DEF_PRC THEN CALL HIST_REC TKEY, ''
         ELSE CALL HIST_REC TKEY, IN_PRC
      END
      CALL FSSCLOSE

      IF TKEY = #PFK03 THEN RETURN
      IF TKEY <> #ENTER THEN ITERATE

      IF \DATATYPE(IN_QTY, 'W') | IN_QTY <= 0 | IN_QTY > MAXQTY THEN DO
         TRMSG = 'Quantity must be between 1 and ' || MAXQTY || '.'
         ITERATE
      END
      IF \DATATYPE(IN_PRC, 'W') | IN_PRC <= 0 THEN DO
         TRMSG = 'Unit price must be a positive whole number.'
         ITERATE
      END
      DEF_QTY = IN_QTY
      DEF_PRC = IN_PRC

      TOTAL = IN_QTY * IN_PRC
      IF IS_SELL = 1 THEN DO
         IF TOTAL > STRIP(MONEY) THEN DO
            TRMSG = 'Total (' || TOTAL || ') exceeds your credits (' || STRIP(MONEY) || ').'
            ITERATE
         END
         MIN_OK = TRUNC(BPRICE * 0.85)
         LOW_OK = TRUNC(BPRICE * 0.75)
         IF IN_PRC < LOW_OK | (IN_PRC < MIN_OK & RANDOM(1, 100) > 40) THEN DO
            Q = RANDOM(1, sellrefuse.0)
            TRMSG = sellrefuse.Q
            CALL MACRO_ABORT
            ITERATE
         END
         MONEY = STRIP(MONEY) - TOTAL
         TBANK = STRIP(TBANK) + TOTAL
         SELECT
            WHEN PROD = 1 THEN DO ; TFOOD = PSTOCK - IN_QTY ; FOOD = SHCARGO + IN_QTY ; END
            WHEN PROD = 2 THEN DO ; TEQUIP = PSTOCK - IN_QTY ; EQUIP = SHCARGO + IN_QTY ; END
            OTHERWISE DO ; TMATL = PSTOCK - IN_QTY ; MATL = SHCARGO + IN_QTY ; END
         END
         CALL UPDATEUSER
         CALL UPDATEPORT
         IF IN_PRC < BPRICE THEN DO
            Q = RANDOM(1, sellaccept.0)
            PORTMSG = sellaccept.Q
         END
         ELSE
            PORTMSG = 'Bought ' || IN_QTY || ' ' || CNAME || ' for ' || TOTAL || ' credits.'
         RETURN
      END
      ELSE DO
         MAX_OK = TRUNC(BPRICE * 1.15)
         HI_OK  = TRUNC(BPRICE * 1.25)
         IF IN_PRC > HI_OK | (IN_PRC > MAX_OK & RANDOM(1, 100) > 40) THEN DO
            Q = RANDOM(1, buyrefuse.0)
            TRMSG = buyrefuse.Q
            CALL MACRO_ABORT
            ITERATE
         END
         MONEY = STRIP(MONEY) + TOTAL
         SELECT
            WHEN PROD = 1 THEN DO ; TFOOD = PSTOCK + IN_QTY ; FOOD = SHCARGO - IN_QTY ; END
            WHEN PROD = 2 THEN DO ; TEQUIP = PSTOCK + IN_QTY ; EQUIP = SHCARGO - IN_QTY ; END
            OTHERWISE DO ; TMATL = PSTOCK + IN_QTY ; MATL = SHCARGO - IN_QTY ; END
         END
         CALL UPDATEUSER
         CALL UPDATEPORT
         IF IN_PRC > BPRICE THEN DO
            Q = RANDOM(1, buyaccept.0)
            PORTMSG = buyaccept.Q
         END
         ELSE
            PORTMSG = 'Sold ' || IN_QTY || ' ' || CNAME || ' for ' || TOTAL || ' credits.'
         RETURN
      END
   END
   RETURN
