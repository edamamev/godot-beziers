extends Node3D

# https://arxiv.org/pdf/2407.17675

func _ready():
    #draw_ellipse(Vector3(0,0,0), Vector3(2,0,0), Vector3(0,1,0))
    #_draw_text_cubics()
    #draw_elliptical_arc(Vector3(0,0,0), Vector3(2,0,0), Vector3(0,1,0), 0, PI / 3)
    pass


func _draw_text_cubics():
    var points = PackedVector3Array([
        # Quadrant 1 Coords
        Vector3(1, 0, 0),
        Vector3(1, 0.55228475, 0),
        Vector3(0.55228475, 1, 0),
        Vector3(0, 1, 0)
    ])
    
    $b1.points = _get_cubic_bezier(points[0], points[1], points[2], points[3], 16)
    pass

func _get_cubic_bezier(p0: Vector3, c0: Vector3, c1: Vector3, p1: Vector3, resolution: float = 16):
    var output = PackedVector3Array()
    #output.append(p0)
    for i in range(resolution + 1):
        output.append(_cubic_bezier(p0, c0, c1, p1, i / resolution))
    return output

func _cubic_bezier(p0: Vector3, c0: Vector3, c1: Vector3, p1: Vector3, t: float):
    var q0 = p0.lerp(c0, t)
    var q1 = c0.lerp(c1, t)
    var q2 = c1.lerp(p1, t)
    
    var r0 = q0.lerp(q1, t)
    var r1 = q1.lerp(q2, t)
    
    return r0.lerp(r1, t)



func draw_elliptical_arc(C: Vector3, P: Vector3, Q: Vector3, astart: float, asweep: float):
    const maxphi = PI / 2
    
    var temp = Vector3()
    var p1 = Vector3()
    var c1 = Vector3()
    var c2 = Vector3()
    var p2 = Vector3()
    
    if (asweep == 0):
        return
    
    # Conver P&Q to Center-Relative Coords
    P.x -= C.x
    P.y -= C.y
    Q.x -= C.x
    Q.y -= C.y
    
    # Create P' and Q'
    if (astart != 0):
        var cosa = cos(astart)
        var sina = sin(astart)
        temp.x = P.x * cosa + Q.x * sina
        temp.y = P.y * cosa + Q.y * sina
        Q.x = Q.x * cosa - P.x * sina
        Q.y = Q.y * cosa - P.y * sina
        P = temp
    
    # Set Starting Point for Arc
    p2.x = P.x + C.x
    p2.y = P.y + C.y
    
    # Handle negative sweep angle
    if (asweep < 0):
        Q.x = -Q.x
        Q.y = -Q.y
        asweep = -asweep
    if (asweep > TAU):
        asweep = TAU
    
    # If the sweep angle exceeds a single curve segment,
    # create multiple arcs to fit the segment
    var number_of_segments = 1
    var phi = asweep
    if (asweep > maxphi):
        number_of_segments = ceil(asweep / maxphi)
        phi = asweep / number_of_segments
    
    # Use turning parameter to calculate c2
    var tang = (4.0 / 3) * tan(phi/4)
    c2.x = p2.x - tang * Q.x
    c2.y = p2.y - tang * Q.y
    
    # For each arc of 'phi' radians, plot a bezier curve
    var cosp = cos(phi)
    var sinp = sin(phi)
    var curves = []
    for i in range(number_of_segments):
        p1 = p2
        c1.x = p1.x + p1.x - c2.x
        c1.y = p1.y + p1.y - c2.y
        temp.x = P.x * cosp + Q.x * sinp
        temp.y = P.y * cosp + Q.y * sinp
        Q.x = Q.x * cosp - P.y * sinp
        Q.y = Q.y * cosp - P.y * sinp
        P = temp
        p2.x = P.x + C.x
        p2.y = P.y + C.y
        c2.x = p2.x - tang * Q.x
        c2.y = p2.y - tang * Q.y
        var curve_points = _get_cubic_bezier(p1, c1, c2, p2, 16)
        var curve = Polyline3D.new()
        curve.points = curve_points
        self.add_child(curve)
    
    pass

# 
# astart & asweep are expressed in radians
func draw_ellipse(C: Vector3, P: Vector3, Q: Vector3):
    var polylines = [Polyline3D, Polyline3D, Polyline3D, Polyline3D]
    
    var number_of_segments = 4.0
    var angle = 2 * PI / number_of_segments
    var cosp = cos(angle)
    var sinp = sin(angle)
    var tang = (4.0/3) * tan(angle/4)
    
    var temp = Vector3()
    var p1 = Vector3()
    var c1 = Vector3()
    var c2 = Vector3()
    var p2 = Vector3()
    
    # Save Ellipse Starting Point
    p2 = P
    
    # Convert P&Q to center relative coords
    P.x -= C.x
    P.y -= C.y
    Q.x -= C.x
    Q.y -= C.y
    
    # Calculate Inital Bezier Control Points
    c2.x = p2.x - tang * Q.x
    c2.y = p2.y - tang * Q.y
    
    # For each elliptical arc of 'angle' radians,
    # We're plotting a bezier curve segment
    var output_points = PackedVector3Array()
    for i in range(number_of_segments):
        p1 = p2
        c1.x = p1.x + (p1.x - c2.x)
        c1.y = p1.y + (p1.y - c2.y)
        temp.x = P.x * cosp + Q.x * sinp
        temp.y = P.y * cosp + Q.y * sinp
        Q.x = Q.x * cosp - P.x * sinp
        Q.y = Q.y * cosp - P.y * sinp
        P = temp
        p2.x = P.x + C.x
        p2.y = P.y + C.y
        c2.x = p2.x - tang * Q.x
        c2.y = p2.y - tang * Q.y
        output_points.append_array([p1, c1, c2, p2])
    
    $b1.points = _get_cubic_bezier(
        output_points[0], output_points[1], output_points[2], output_points[3], 16
    )
    $b2.points = _get_cubic_bezier(
        output_points[4], output_points[5], output_points[6], output_points[7], 16
    )
    $b3.points = _get_cubic_bezier(
        output_points[8], output_points[9], output_points[10], output_points[11], 16
    )
    $b4.points = _get_cubic_bezier(
        output_points[12], output_points[13], output_points[14], output_points[15], 16
    )
    pass
