"""Anatomical pose maps for restored 192 px battle turnarounds."""
from math import exp
from PIL import Image


def clamp(value):
    return max(0, min(1, value))


def rabbit(x, y, state, frame):
    # x increases toward the tail. Keep toes planted during anticipation.
    jump, crouch, drive, ear, ribbon = (
        [(0, 0, 0, 0, 0), (0, 1, 0, 2, -2), (0, 2, 0, 1, -4), (0, 1, 0, -1, -2)],
        [(0, 6, -2, 5, -3), (0, 17, -6, 13, -6), (22, -4, 17, 19, 14), (4, 5, 7, -6, 8)],
        [(5, 9, -10, -8, 9), (1, 13, -6, -10, 4), (0, 5, -2, 5, -5), (0, 0, 0, 0, 0)],
    )[state][frame]
    top = clamp((180-y)/46)
    ears = clamp((111-y)/50)
    tail = clamp((x-99)/34) * clamp((y-111)/29)
    dx = -drive + ear*ears + 0.24*crouch*top
    dy = -jump + crouch*top + ribbon*tail
    return dx, dy


def knot(x, y, state, frame):
    # The eye stays rigid; the loops pull inward before the tassels whip out.
    pull, tassel, twist, bob = (
        [(0, 0, 0, 0), (1, 2, 1, -1), (2, 1, 0, -2), (1, -1, -1, -1)],
        [(3, -4, -2, 1), (11, -10, -5, 4), (-5, 21, 9, -5), (1, 6, 3, -1)],
        [(-6, 10, -7, -3), (7, 5, -4, 3), (3, -5, 2, 1), (0, 0, 0, 0)],
    )[state][frame]
    loops = clamp((87-y)/28)
    lateral = max(-1, min(1, (x-95)/36))
    pendants = clamp((y-97)/43) * clamp((abs(x-95)-18)/23)
    chest = exp(-((y-83)/40)**2)
    dx = -pull*lateral*loops + tassel*lateral*pendants - twist*chest
    dy = bob + pull*loops*.65 - abs(tassel)*pendants*.6 + twist*lateral*pendants
    return dx, dy


def dobrinco(x, y, state, frame):
    flap, lift, dart = (
        [(0,4,0),(4,7,0),(0,9,0),(-3,6,0)],
        [(5,5,-2),(10,2,-5),(-10,16,11),(-2,8,4)],
        [(-6,8,-7),(7,4,-3),(3,6,1),(0,4,0)],
    )[state][frame]
    wing = clamp((abs(x-96)-12)/23) * clamp((y-125)/22)
    side = 1 if x>96 else -1
    return -dart - side*flap*wing*.55, -lift + wing*flap


def dobrim(x, y, state, frame):
    fold, pounce, wag = (
        [(0,0,0),(1,0,4),(2,0,0),(1,0,-4)],
        [(4,-2,4),(9,-4,9),(-8,12,-6),(3,3,-4)],
        [(6,-6,-8),(9,-3,-2),(2,0,4),(0,0,0)],
    )[state][frame]
    chest = exp(-((x-84)/30)**2) * clamp((180-y)/24)
    tail = clamp((x-110)/25) * clamp((155-y)/30)
    paw = clamp((91-x)/34) * clamp((y-153)/22)
    return -pounce*(.6+paw*.4)+fold*chest, fold*chest-max(pounce,0)*.45+wag*tail


def dober(x, y, state, frame):
    lean, trim, stride = (
        [(0,0,0),(1,2,0),(2,0,0),(1,-2,0)],
        [(-3,4,-2),(-7,12,-6),(12,-10,8),(4,-4,3)],
        [(-8,10,-3),(-4,6,-2),(2,-3,0),(0,0,0)],
    )[state][frame]
    sail = clamp((108-y)/57)
    feet = clamp((y-137)/39)
    lead = max(-1,min(1,(92-x)/55))
    return -lean*(1-feet)+trim*sail-stride*lead*feet, -trim*sail*.65-abs(stride)*feet*.55


def dobracula(x, y, state, frame):
    guard, blade, hem = (
        [(0,0,0),(1,0,2),(1,0,4),(0,0,2)],
        [(-2,-3,3),(-4,-5,7),(9,13,-9),(3,4,-4)],
        [(-6,-5,9),(-3,-2,5),(1,1,-2),(0,0,0)],
    )[state][frame]
    upper = clamp((179-y)/66)
    sword = clamp((84-x)/16)*clamp((y-70)/18)
    cloak = clamp((x-95)/46)*clamp((y-76)/62)
    body_x = -guard*upper + hem*cloak
    body_y = -abs(hem)*cloak*.35
    # The steel and grip travel together while the shoulder absorbs the lunge.
    return (body_x*(1-sword) - (guard*.6+blade*.35)*sword,
            body_y*(1-sword) - blade*.35*sword)


def azulao(x, y, state, frame):
    flap, lift, dash = (
        [(0,2,0),(9,5,0),(0,8,0),(-8,5,0)],
        [(-5,4,-2),(-13,8,-5),(12,11,11),(5,5,3)],
        [(10,7,-7),(6,1,-4),(-4,3,1),(0,2,0)],
    )[state][frame]
    wing = clamp((abs(x-96)-23)/45) * clamp((147-y)/21)
    ribbon = clamp((y-116)/44)
    return -dash + ribbon*(flap*.48+dash*.65), -lift + flap*wing


def mata(x, y, state, frame):
    curl, sway, rise = (
        [(0,0,2),(4,3,4),(0,5,7),(-4,2,4)],
        [(4,-3,4),(10,-6,2),(-12,10,11),(-3,4,5)],
        [(9,-7,8),(5,-4,3),(-3,1,4),(0,0,2)],
    )[state][frame]
    leaf = clamp((abs(x-96)-17)/49)
    stem = clamp((y-124)/36)
    return -sway + stem*(curl+sway*.6), -rise + curl*leaf*(1-stem)


def lacertubo(x, y, state, frame):
    thrust, arch, whip = (
        [(0,0,1),(1,2,5),(2,1,1),(1,0,-4)],
        [(-2,2,-3),(-6,6,-9),(10,-4,12),(3,1,4)],
        [(-7,4,8),(-4,6,4),(1,2,-4),(0,0,1)],
    )[state][frame]
    planted = clamp((181-y)/28)
    tail = clamp((x-124)/30)
    return -thrust*planted + whip*tail*.35, arch*planted + whip*tail


def trinca(x, y, state, frame):
    recoil, flare = (
        [(0,0),(1,3),(2,5),(1,2)],
        [(-2,3),(-5,7),(9,-6),(3,2)],
        [(-6,-4),(-3,4),(1,2),(0,0)],
    )[state][frame]
    foot = clamp((181-y)/47)
    crown = clamp((87-y)/47)
    return -recoil*foot + flare*crown*.65, abs(recoil)*foot*.36 - flare*crown


POSE_MAPS = {"azulao":azulao, "mata":mata, "lacertubo":lacertubo, "trinca-brasas":trinca,
             "rabbito":rabbit, "nozinho":knot, "dobrinco":dobrinco,
             "dobrim":dobrim, "doberman-c":dober, "dobracula":dobracula}


def battle_pose(cell, species, rear, state, frame):
    transform = POSE_MAPS[species]
    key, between = divmod(frame, 2)
    next_key = (key+1)%4 if state == 0 else min(key+1,3)
    # Sample the inverse warp twice to keep attachments continuous at full stretch.
    def sample(x, y):
        u, v = x, y
        for _ in range(2):
            local_x = 192-u if rear else u
            dx, dy = transform(local_x, v, state, key)
            if between:
                nx, ny = transform(local_x, v, state, next_key)
                dx, dy = (dx+nx)*.5, (dy+ny)*.5
            u, v = x + (dx if rear else -dx), y-dy
        return u, v

    step = 6
    coords = range(0, 193, step)
    points = {(x, y): sample(x,y) for x in coords for y in coords}
    mesh = []
    for y in range(0, 192, step):
        for x in range(0, 192, step):
            r, b = x+step, y+step
            quad = points[x,y] + points[x,b] + points[r,b] + points[r,y]
            mesh.append(((x,y,r,b),quad))
    return cell.transform(cell.size, Image.Transform.MESH, mesh, Image.Resampling.NEAREST)
