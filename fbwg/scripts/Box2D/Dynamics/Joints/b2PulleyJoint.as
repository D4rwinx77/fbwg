package Box2D.Dynamics.Joints
{
   import Box2D.Common.Math.b2Mat22;
   import Box2D.Common.Math.b2Math;
   import Box2D.Common.Math.b2Vec2;
   import Box2D.Common.b2Settings;
   import Box2D.Dynamics.b2Body;
   import Box2D.Dynamics.b2TimeStep;
   
   public class b2PulleyJoint extends b2Joint
   {
      
      public static const b2_minPulleyLength:Number = 2;
      
      public var m_ground:b2Body;
      
      public var m_groundAnchor1:b2Vec2;
      
      public var m_groundAnchor2:b2Vec2;
      
      public var m_localAnchor1:b2Vec2;
      
      public var m_localAnchor2:b2Vec2;
      
      public var m_u1:b2Vec2;
      
      public var m_u2:b2Vec2;
      
      public var m_constant:Number;
      
      public var m_ratio:Number;
      
      public var m_maxLength1:Number;
      
      public var m_maxLength2:Number;
      
      public var m_pulleyMass:Number;
      
      public var m_limitMass1:Number;
      
      public var m_limitMass2:Number;
      
      public var m_force:Number;
      
      public var m_limitForce1:Number;
      
      public var m_limitForce2:Number;
      
      public var m_positionImpulse:Number;
      
      public var m_limitPositionImpulse1:Number;
      
      public var m_limitPositionImpulse2:Number;
      
      public var m_state:int;
      
      public var m_limitState1:int;
      
      public var m_limitState2:int;
      
      public function b2PulleyJoint(param1:b2PulleyJointDef)
      {
         var _loc2_:b2Mat22 = null;
         var _loc3_:Number = NaN;
         var _loc4_:Number = NaN;
         this.m_groundAnchor1 = new b2Vec2();
         this.m_groundAnchor2 = new b2Vec2();
         this.m_localAnchor1 = new b2Vec2();
         this.m_localAnchor2 = new b2Vec2();
         this.m_u1 = new b2Vec2();
         this.m_u2 = new b2Vec2();
         super(param1);
         this.m_ground = m_body1.m_world.m_groundBody;
         this.m_groundAnchor1.x = param1.groundAnchor1.x - this.m_ground.m_xf.position.x;
         this.m_groundAnchor1.y = param1.groundAnchor1.y - this.m_ground.m_xf.position.y;
         this.m_groundAnchor2.x = param1.groundAnchor2.x - this.m_ground.m_xf.position.x;
         this.m_groundAnchor2.y = param1.groundAnchor2.y - this.m_ground.m_xf.position.y;
         this.m_localAnchor1.SetV(param1.localAnchor1);
         this.m_localAnchor2.SetV(param1.localAnchor2);
         this.m_ratio = param1.ratio;
         this.m_constant = param1.length1 + this.m_ratio * param1.length2;
         this.m_maxLength1 = b2Math.b2Min(param1.maxLength1,this.m_constant - this.m_ratio * b2_minPulleyLength);
         this.m_maxLength2 = b2Math.b2Min(param1.maxLength2,(this.m_constant - b2_minPulleyLength) / this.m_ratio);
         this.m_force = 0;
         this.m_limitForce1 = 0;
         this.m_limitForce2 = 0;
      }
      
      override public function GetAnchor1() : b2Vec2
      {
         return m_body1.GetWorldPoint(this.m_localAnchor1);
      }
      
      override public function GetAnchor2() : b2Vec2
      {
         return m_body2.GetWorldPoint(this.m_localAnchor2);
      }
      
      override public function GetReactionForce() : b2Vec2
      {
         var _loc1_:b2Vec2 = this.m_u2.Copy();
         _loc1_.Multiply(this.m_force);
         return _loc1_;
      }
      
      override public function GetReactionTorque() : Number
      {
         return 0;
      }
      
      public function GetGroundAnchor1() : b2Vec2
      {
         var _loc1_:b2Vec2 = this.m_ground.m_xf.position.Copy();
         _loc1_.Add(this.m_groundAnchor1);
         return _loc1_;
      }
      
      public function GetGroundAnchor2() : b2Vec2
      {
         var _loc1_:b2Vec2 = this.m_ground.m_xf.position.Copy();
         _loc1_.Add(this.m_groundAnchor2);
         return _loc1_;
      }
      
      public function GetLength1() : Number
      {
         var _loc1_:b2Vec2 = m_body1.GetWorldPoint(this.m_localAnchor1);
         var _loc2_:Number = this.m_ground.m_xf.position.x + this.m_groundAnchor1.x;
         var _loc3_:Number = this.m_ground.m_xf.position.y + this.m_groundAnchor1.y;
         var _loc4_:Number = _loc1_.x - _loc2_;
         var _loc5_:Number = _loc1_.y - _loc3_;
         return Math.sqrt(_loc4_ * _loc4_ + _loc5_ * _loc5_);
      }
      
      public function GetLength2() : Number
      {
         var _loc1_:b2Vec2 = m_body2.GetWorldPoint(this.m_localAnchor2);
         var _loc2_:Number = this.m_ground.m_xf.position.x + this.m_groundAnchor2.x;
         var _loc3_:Number = this.m_ground.m_xf.position.y + this.m_groundAnchor2.y;
         var _loc4_:Number = _loc1_.x - _loc2_;
         var _loc5_:Number = _loc1_.y - _loc3_;
         return Math.sqrt(_loc4_ * _loc4_ + _loc5_ * _loc5_);
      }
      
      public function GetRatio() : Number
      {
         return this.m_ratio;
      }
      
      override public function InitVelocityConstraints(param1:b2TimeStep) : void
      {
         var _loc2_:b2Mat22 = null;
         var _loc3_:Number = NaN;
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc7_:b2Body = m_body1;
         var _loc8_:b2Body = m_body2;
         _loc2_ = _loc7_.m_xf.R;
         var _loc9_:Number = this.m_localAnchor1.x - _loc7_.m_sweep.localCenter.x;
         var _loc10_:Number = this.m_localAnchor1.y - _loc7_.m_sweep.localCenter.y;
         var _loc11_:Number = _loc2_.col1.x * _loc9_ + _loc2_.col2.x * _loc10_;
         _loc10_ = _loc2_.col1.y * _loc9_ + _loc2_.col2.y * _loc10_;
         _loc9_ = _loc11_;
         _loc2_ = _loc8_.m_xf.R;
         var _loc12_:Number = this.m_localAnchor2.x - _loc8_.m_sweep.localCenter.x;
         var _loc13_:Number = this.m_localAnchor2.y - _loc8_.m_sweep.localCenter.y;
         _loc11_ = _loc2_.col1.x * _loc12_ + _loc2_.col2.x * _loc13_;
         _loc13_ = _loc2_.col1.y * _loc12_ + _loc2_.col2.y * _loc13_;
         _loc12_ = _loc11_;
         var _loc14_:Number = _loc7_.m_sweep.c.x + _loc9_;
         var _loc15_:Number = _loc7_.m_sweep.c.y + _loc10_;
         var _loc16_:Number = _loc8_.m_sweep.c.x + _loc12_;
         var _loc17_:Number = _loc8_.m_sweep.c.y + _loc13_;
         var _loc18_:Number = this.m_ground.m_xf.position.x + this.m_groundAnchor1.x;
         var _loc19_:Number = this.m_ground.m_xf.position.y + this.m_groundAnchor1.y;
         var _loc20_:Number = this.m_ground.m_xf.position.x + this.m_groundAnchor2.x;
         var _loc21_:Number = this.m_ground.m_xf.position.y + this.m_groundAnchor2.y;
         this.m_u1.Set(_loc14_ - _loc18_,_loc15_ - _loc19_);
         this.m_u2.Set(_loc16_ - _loc20_,_loc17_ - _loc21_);
         var _loc22_:Number = this.m_u1.Length();
         var _loc23_:Number = this.m_u2.Length();
         if(_loc22_ > b2Settings.b2_linearSlop)
         {
            this.m_u1.Multiply(1 / _loc22_);
         }
         else
         {
            this.m_u1.SetZero();
         }
         if(_loc23_ > b2Settings.b2_linearSlop)
         {
            this.m_u2.Multiply(1 / _loc23_);
         }
         else
         {
            this.m_u2.SetZero();
         }
         var _loc24_:Number = this.m_constant - _loc22_ - this.m_ratio * _loc23_;
         if(_loc24_ > 0)
         {
            this.m_state = e_inactiveLimit;
            this.m_force = 0;
         }
         else
         {
            this.m_state = e_atUpperLimit;
            this.m_positionImpulse = 0;
         }
         if(_loc22_ < this.m_maxLength1)
         {
            this.m_limitState1 = e_inactiveLimit;
            this.m_limitForce1 = 0;
         }
         else
         {
            this.m_limitState1 = e_atUpperLimit;
            this.m_limitPositionImpulse1 = 0;
         }
         if(_loc23_ < this.m_maxLength2)
         {
            this.m_limitState2 = e_inactiveLimit;
            this.m_limitForce2 = 0;
         }
         else
         {
            this.m_limitState2 = e_atUpperLimit;
            this.m_limitPositionImpulse2 = 0;
         }
         var _loc25_:Number = _loc9_ * this.m_u1.y - _loc10_ * this.m_u1.x;
         var _loc26_:Number = _loc12_ * this.m_u2.y - _loc13_ * this.m_u2.x;
         this.m_limitMass1 = _loc7_.m_invMass + _loc7_.m_invI * _loc25_ * _loc25_;
         this.m_limitMass2 = _loc8_.m_invMass + _loc8_.m_invI * _loc26_ * _loc26_;
         this.m_pulleyMass = this.m_limitMass1 + this.m_ratio * this.m_ratio * this.m_limitMass2;
         this.m_limitMass1 = 1 / this.m_limitMass1;
         this.m_limitMass2 = 1 / this.m_limitMass2;
         this.m_pulleyMass = 1 / this.m_pulleyMass;
         if(param1.warmStarting)
         {
            _loc3_ = param1.dt * (-this.m_force - this.m_limitForce1) * this.m_u1.x;
            _loc4_ = param1.dt * (-this.m_force - this.m_limitForce1) * this.m_u1.y;
            _loc5_ = param1.dt * (-this.m_ratio * this.m_force - this.m_limitForce2) * this.m_u2.x;
            _loc6_ = param1.dt * (-this.m_ratio * this.m_force - this.m_limitForce2) * this.m_u2.y;
            _loc7_.m_linearVelocity.x += _loc7_.m_invMass * _loc3_;
            _loc7_.m_linearVelocity.y += _loc7_.m_invMass * _loc4_;
            _loc7_.m_angularVelocity += _loc7_.m_invI * (_loc9_ * _loc4_ - _loc10_ * _loc3_);
            _loc8_.m_linearVelocity.x += _loc8_.m_invMass * _loc5_;
            _loc8_.m_linearVelocity.y += _loc8_.m_invMass * _loc6_;
            _loc8_.m_angularVelocity += _loc8_.m_invI * (_loc12_ * _loc6_ - _loc13_ * _loc5_);
         }
         else
         {
            this.m_force = 0;
            this.m_limitForce1 = 0;
            this.m_limitForce2 = 0;
         }
      }
      
      override public function SolveVelocityConstraints(param1:b2TimeStep) : void
      {
         var _loc2_:b2Mat22 = null;
         var _loc3_:Number = NaN;
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc8_:Number = NaN;
         var _loc9_:Number = NaN;
         var _loc10_:Number = NaN;
         var _loc11_:Number = NaN;
         var _loc12_:Number = NaN;
         var _loc13_:Number = NaN;
         var _loc14_:b2Body = m_body1;
         var _loc15_:b2Body = m_body2;
         _loc2_ = _loc14_.m_xf.R;
         var _loc16_:Number = this.m_localAnchor1.x - _loc14_.m_sweep.localCenter.x;
         var _loc17_:Number = this.m_localAnchor1.y - _loc14_.m_sweep.localCenter.y;
         var _loc18_:Number = _loc2_.col1.x * _loc16_ + _loc2_.col2.x * _loc17_;
         _loc17_ = _loc2_.col1.y * _loc16_ + _loc2_.col2.y * _loc17_;
         _loc16_ = _loc18_;
         _loc2_ = _loc15_.m_xf.R;
         var _loc19_:Number = this.m_localAnchor2.x - _loc15_.m_sweep.localCenter.x;
         var _loc20_:Number = this.m_localAnchor2.y - _loc15_.m_sweep.localCenter.y;
         _loc18_ = _loc2_.col1.x * _loc19_ + _loc2_.col2.x * _loc20_;
         _loc20_ = _loc2_.col1.y * _loc19_ + _loc2_.col2.y * _loc20_;
         _loc19_ = _loc18_;
         if(this.m_state == e_atUpperLimit)
         {
            _loc3_ = _loc14_.m_linearVelocity.x + -_loc14_.m_angularVelocity * _loc17_;
            _loc4_ = _loc14_.m_linearVelocity.y + _loc14_.m_angularVelocity * _loc16_;
            _loc5_ = _loc15_.m_linearVelocity.x + -_loc15_.m_angularVelocity * _loc20_;
            _loc6_ = _loc15_.m_linearVelocity.y + _loc15_.m_angularVelocity * _loc19_;
            _loc11_ = -(this.m_u1.x * _loc3_ + this.m_u1.y * _loc4_) - this.m_ratio * (this.m_u2.x * _loc5_ + this.m_u2.y * _loc6_);
            _loc12_ = -param1.inv_dt * this.m_pulleyMass * _loc11_;
            _loc13_ = this.m_force;
            this.m_force = b2Math.b2Max(0,this.m_force + _loc12_);
            _loc12_ = this.m_force - _loc13_;
            _loc7_ = -param1.dt * _loc12_ * this.m_u1.x;
            _loc8_ = -param1.dt * _loc12_ * this.m_u1.y;
            _loc9_ = -param1.dt * this.m_ratio * _loc12_ * this.m_u2.x;
            _loc10_ = -param1.dt * this.m_ratio * _loc12_ * this.m_u2.y;
            _loc14_.m_linearVelocity.x += _loc14_.m_invMass * _loc7_;
            _loc14_.m_linearVelocity.y += _loc14_.m_invMass * _loc8_;
            _loc14_.m_angularVelocity += _loc14_.m_invI * (_loc16_ * _loc8_ - _loc17_ * _loc7_);
            _loc15_.m_linearVelocity.x += _loc15_.m_invMass * _loc9_;
            _loc15_.m_linearVelocity.y += _loc15_.m_invMass * _loc10_;
            _loc15_.m_angularVelocity += _loc15_.m_invI * (_loc19_ * _loc10_ - _loc20_ * _loc9_);
         }
         if(this.m_limitState1 == e_atUpperLimit)
         {
            _loc3_ = _loc14_.m_linearVelocity.x + -_loc14_.m_angularVelocity * _loc17_;
            _loc4_ = _loc14_.m_linearVelocity.y + _loc14_.m_angularVelocity * _loc16_;
            _loc11_ = -(this.m_u1.x * _loc3_ + this.m_u1.y * _loc4_);
            _loc12_ = -param1.inv_dt * this.m_limitMass1 * _loc11_;
            _loc13_ = this.m_limitForce1;
            this.m_limitForce1 = b2Math.b2Max(0,this.m_limitForce1 + _loc12_);
            _loc12_ = this.m_limitForce1 - _loc13_;
            _loc7_ = -param1.dt * _loc12_ * this.m_u1.x;
            _loc8_ = -param1.dt * _loc12_ * this.m_u1.y;
            _loc14_.m_linearVelocity.x += _loc14_.m_invMass * _loc7_;
            _loc14_.m_linearVelocity.y += _loc14_.m_invMass * _loc8_;
            _loc14_.m_angularVelocity += _loc14_.m_invI * (_loc16_ * _loc8_ - _loc17_ * _loc7_);
         }
         if(this.m_limitState2 == e_atUpperLimit)
         {
            _loc5_ = _loc15_.m_linearVelocity.x + -_loc15_.m_angularVelocity * _loc20_;
            _loc6_ = _loc15_.m_linearVelocity.y + _loc15_.m_angularVelocity * _loc19_;
            _loc11_ = -(this.m_u2.x * _loc5_ + this.m_u2.y * _loc6_);
            _loc12_ = -param1.inv_dt * this.m_limitMass2 * _loc11_;
            _loc13_ = this.m_limitForce2;
            this.m_limitForce2 = b2Math.b2Max(0,this.m_limitForce2 + _loc12_);
            _loc12_ = this.m_limitForce2 - _loc13_;
            _loc9_ = -param1.dt * _loc12_ * this.m_u2.x;
            _loc10_ = -param1.dt * _loc12_ * this.m_u2.y;
            _loc15_.m_linearVelocity.x += _loc15_.m_invMass * _loc9_;
            _loc15_.m_linearVelocity.y += _loc15_.m_invMass * _loc10_;
            _loc15_.m_angularVelocity += _loc15_.m_invI * (_loc19_ * _loc10_ - _loc20_ * _loc9_);
         }
      }
      
      override public function SolvePositionConstraints() : Boolean
      {
         var _loc1_:b2Mat22 = null;
         var _loc2_:Number = NaN;
         var _loc3_:Number = NaN;
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc8_:Number = NaN;
         var _loc9_:Number = NaN;
         var _loc10_:Number = NaN;
         var _loc11_:Number = NaN;
         var _loc12_:Number = NaN;
         var _loc13_:Number = NaN;
         var _loc14_:Number = NaN;
         var _loc15_:Number = NaN;
         var _loc16_:Number = NaN;
         var _loc17_:b2Body = m_body1;
         var _loc18_:b2Body = m_body2;
         var _loc19_:Number = this.m_ground.m_xf.position.x + this.m_groundAnchor1.x;
         var _loc20_:Number = this.m_ground.m_xf.position.y + this.m_groundAnchor1.y;
         var _loc21_:Number = this.m_ground.m_xf.position.x + this.m_groundAnchor2.x;
         var _loc22_:Number = this.m_ground.m_xf.position.y + this.m_groundAnchor2.y;
         var _loc23_:Number = 0;
         if(this.m_state == e_atUpperLimit)
         {
            _loc1_ = _loc17_.m_xf.R;
            _loc2_ = this.m_localAnchor1.x - _loc17_.m_sweep.localCenter.x;
            _loc3_ = this.m_localAnchor1.y - _loc17_.m_sweep.localCenter.y;
            _loc16_ = _loc1_.col1.x * _loc2_ + _loc1_.col2.x * _loc3_;
            _loc3_ = _loc1_.col1.y * _loc2_ + _loc1_.col2.y * _loc3_;
            _loc2_ = _loc16_;
            _loc1_ = _loc18_.m_xf.R;
            _loc4_ = this.m_localAnchor2.x - _loc18_.m_sweep.localCenter.x;
            _loc5_ = this.m_localAnchor2.y - _loc18_.m_sweep.localCenter.y;
            _loc16_ = _loc1_.col1.x * _loc4_ + _loc1_.col2.x * _loc5_;
            _loc5_ = _loc1_.col1.y * _loc4_ + _loc1_.col2.y * _loc5_;
            _loc4_ = _loc16_;
            _loc6_ = _loc17_.m_sweep.c.x + _loc2_;
            _loc7_ = _loc17_.m_sweep.c.y + _loc3_;
            _loc8_ = _loc18_.m_sweep.c.x + _loc4_;
            _loc9_ = _loc18_.m_sweep.c.y + _loc5_;
            this.m_u1.Set(_loc6_ - _loc19_,_loc7_ - _loc20_);
            this.m_u2.Set(_loc8_ - _loc21_,_loc9_ - _loc22_);
            _loc10_ = this.m_u1.Length();
            _loc11_ = this.m_u2.Length();
            if(_loc10_ > b2Settings.b2_linearSlop)
            {
               this.m_u1.Multiply(1 / _loc10_);
            }
            else
            {
               this.m_u1.SetZero();
            }
            if(_loc11_ > b2Settings.b2_linearSlop)
            {
               this.m_u2.Multiply(1 / _loc11_);
            }
            else
            {
               this.m_u2.SetZero();
            }
            _loc12_ = this.m_constant - _loc10_ - this.m_ratio * _loc11_;
            _loc23_ = b2Math.b2Max(_loc23_,-_loc12_);
            _loc12_ = b2Math.b2Clamp(_loc12_ + b2Settings.b2_linearSlop,-b2Settings.b2_maxLinearCorrection,0);
            _loc13_ = -this.m_pulleyMass * _loc12_;
            _loc14_ = this.m_positionImpulse;
            this.m_positionImpulse = b2Math.b2Max(0,this.m_positionImpulse + _loc13_);
            _loc13_ = this.m_positionImpulse - _loc14_;
            _loc6_ = -_loc13_ * this.m_u1.x;
            _loc7_ = -_loc13_ * this.m_u1.y;
            _loc8_ = -this.m_ratio * _loc13_ * this.m_u2.x;
            _loc9_ = -this.m_ratio * _loc13_ * this.m_u2.y;
            _loc17_.m_sweep.c.x += _loc17_.m_invMass * _loc6_;
            _loc17_.m_sweep.c.y += _loc17_.m_invMass * _loc7_;
            _loc17_.m_sweep.a += _loc17_.m_invI * (_loc2_ * _loc7_ - _loc3_ * _loc6_);
            _loc18_.m_sweep.c.x += _loc18_.m_invMass * _loc8_;
            _loc18_.m_sweep.c.y += _loc18_.m_invMass * _loc9_;
            _loc18_.m_sweep.a += _loc18_.m_invI * (_loc4_ * _loc9_ - _loc5_ * _loc8_);
            _loc17_.SynchronizeTransform();
            _loc18_.SynchronizeTransform();
         }
         if(this.m_limitState1 == e_atUpperLimit)
         {
            _loc1_ = _loc17_.m_xf.R;
            _loc2_ = this.m_localAnchor1.x - _loc17_.m_sweep.localCenter.x;
            _loc3_ = this.m_localAnchor1.y - _loc17_.m_sweep.localCenter.y;
            _loc16_ = _loc1_.col1.x * _loc2_ + _loc1_.col2.x * _loc3_;
            _loc3_ = _loc1_.col1.y * _loc2_ + _loc1_.col2.y * _loc3_;
            _loc2_ = _loc16_;
            _loc6_ = _loc17_.m_sweep.c.x + _loc2_;
            _loc7_ = _loc17_.m_sweep.c.y + _loc3_;
            this.m_u1.Set(_loc6_ - _loc19_,_loc7_ - _loc20_);
            _loc10_ = this.m_u1.Length();
            if(_loc10_ > b2Settings.b2_linearSlop)
            {
               this.m_u1.x *= 1 / _loc10_;
               this.m_u1.y *= 1 / _loc10_;
            }
            else
            {
               this.m_u1.SetZero();
            }
            _loc12_ = this.m_maxLength1 - _loc10_;
            _loc23_ = b2Math.b2Max(_loc23_,-_loc12_);
            _loc12_ = b2Math.b2Clamp(_loc12_ + b2Settings.b2_linearSlop,-b2Settings.b2_maxLinearCorrection,0);
            _loc13_ = -this.m_limitMass1 * _loc12_;
            _loc15_ = this.m_limitPositionImpulse1;
            this.m_limitPositionImpulse1 = b2Math.b2Max(0,this.m_limitPositionImpulse1 + _loc13_);
            _loc13_ = this.m_limitPositionImpulse1 - _loc15_;
            _loc6_ = -_loc13_ * this.m_u1.x;
            _loc7_ = -_loc13_ * this.m_u1.y;
            _loc17_.m_sweep.c.x += _loc17_.m_invMass * _loc6_;
            _loc17_.m_sweep.c.y += _loc17_.m_invMass * _loc7_;
            _loc17_.m_sweep.a += _loc17_.m_invI * (_loc2_ * _loc7_ - _loc3_ * _loc6_);
            _loc17_.SynchronizeTransform();
         }
         if(this.m_limitState2 == e_atUpperLimit)
         {
            _loc1_ = _loc18_.m_xf.R;
            _loc4_ = this.m_localAnchor2.x - _loc18_.m_sweep.localCenter.x;
            _loc5_ = this.m_localAnchor2.y - _loc18_.m_sweep.localCenter.y;
            _loc16_ = _loc1_.col1.x * _loc4_ + _loc1_.col2.x * _loc5_;
            _loc5_ = _loc1_.col1.y * _loc4_ + _loc1_.col2.y * _loc5_;
            _loc4_ = _loc16_;
            _loc8_ = _loc18_.m_sweep.c.x + _loc4_;
            _loc9_ = _loc18_.m_sweep.c.y + _loc5_;
            this.m_u2.Set(_loc8_ - _loc21_,_loc9_ - _loc22_);
            _loc11_ = this.m_u2.Length();
            if(_loc11_ > b2Settings.b2_linearSlop)
            {
               this.m_u2.x *= 1 / _loc11_;
               this.m_u2.y *= 1 / _loc11_;
            }
            else
            {
               this.m_u2.SetZero();
            }
            _loc12_ = this.m_maxLength2 - _loc11_;
            _loc23_ = b2Math.b2Max(_loc23_,-_loc12_);
            _loc12_ = b2Math.b2Clamp(_loc12_ + b2Settings.b2_linearSlop,-b2Settings.b2_maxLinearCorrection,0);
            _loc13_ = -this.m_limitMass2 * _loc12_;
            _loc15_ = this.m_limitPositionImpulse2;
            this.m_limitPositionImpulse2 = b2Math.b2Max(0,this.m_limitPositionImpulse2 + _loc13_);
            _loc13_ = this.m_limitPositionImpulse2 - _loc15_;
            _loc8_ = -_loc13_ * this.m_u2.x;
            _loc9_ = -_loc13_ * this.m_u2.y;
            _loc18_.m_sweep.c.x += _loc18_.m_invMass * _loc8_;
            _loc18_.m_sweep.c.y += _loc18_.m_invMass * _loc9_;
            _loc18_.m_sweep.a += _loc18_.m_invI * (_loc4_ * _loc9_ - _loc5_ * _loc8_);
            _loc18_.SynchronizeTransform();
         }
         return _loc23_ < b2Settings.b2_linearSlop;
      }
   }
}

